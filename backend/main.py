import os
from datetime import datetime
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
import uvicorn
import uuid
from core.orchestrator import ServiceOrchestrator
from models.models import ServiceRequest, OrchestrationResponse, UserRegistration, ProviderRegistration, Provider, AdminStats, LoginRequest, ManualBookingRequest
from db.mock_data import MOCK_USERS, MOCK_PROVIDERS, MOCK_BOOKINGS, save_db
from db.sheets_db import sheets_db

app = FastAPI(title="AI Service Orchestrator API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Allows all origins (good for local dev)
    allow_credentials=True,
    allow_methods=["*"],  # Allows all methods
    allow_headers=["*"],  # Allows all headers
)
orchestrator = ServiceOrchestrator()

def log_auth_event(event_type: str, email: str, success: bool, details: str = ""):
    log_file = os.path.join(os.path.dirname(__file__), 'antigravity.log')
    timestamp = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    status = "SUCCESS" if success else "FAILED"
    try:
        with open(log_file, 'a', encoding='utf-8') as f:
            f.write(f"[{timestamp}] AUTH EVENT | {event_type} | Email: {email} | Status: {status} | Details: {details}\n")
    except Exception as e:
        print(f"Error writing to antigravity.log: {e}")

@app.get("/")
async def root():
    return {"message": "Welcome to AI Service Orchestrator API - Team Service at Home"}

@app.post("/orchestrate", response_model=OrchestrationResponse)
async def orchestrate_service(request: ServiceRequest):
    try:
        response = await orchestrator.execute(request.user_id, request.query)
        return response
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.post("/register/user")
async def register_user(user: UserRegistration):
    try:
        new_user = user.dict()
        new_user['id'] = f"u-{uuid.uuid4().hex[:8]}"
        MOCK_USERS.append(new_user)
        save_db()
        
        # Sync user registration to Google Sheets database
        if sheets_db.active:
            try:
                sheets_db.add_user({
                    "id": new_user['id'],
                    "name": new_user['name'],
                    "email": new_user['email'],
                    "contact_number": new_user['contact_number'],
                    "location": new_user['address'],
                    "password": new_user['password'],
                    "created_at": datetime.now().strftime("%Y-%m-%d %H:%M:%S")
                })
            except Exception as se:
                print(f"Sheets DB error sync user: {se}")
                
        log_auth_event("USER REGISTRATION", user.email, True, f"User ID: {new_user['id']}")
        return {"message": "User registered successfully", "user_id": new_user['id']}
    except Exception as e:
        log_auth_event("USER REGISTRATION", user.email, False, str(e))
        raise HTTPException(status_code=500, detail=str(e))

@app.post("/register/provider")
async def register_provider(provider_reg: ProviderRegistration):
    try:
        new_provider = Provider(
            id=f"p-{uuid.uuid4().hex[:8]}",
            name=provider_reg.name,
            service_type=provider_reg.profession,
            rating=5.0, # default rating
            hourly_rate=provider_reg.hourly_rate,
            location=provider_reg.address,
            availability=True,
            email=provider_reg.email,
            contact_number=provider_reg.contact_number,
            work_experience=provider_reg.work_experience,
            availability_hours=provider_reg.availability_hours,
            password=provider_reg.password
        )
        MOCK_PROVIDERS.append(new_provider)
        save_db()
        
        # Sync provider registration to Google Sheets database
        if sheets_db.active:
            try:
                sheets_db.add_provider({
                    "id": new_provider.id,
                    "name": new_provider.name,
                    "service_type": new_provider.service_type,
                    "rating": str(new_provider.rating),
                    "hourly_rate": str(new_provider.hourly_rate),
                    "location": new_provider.location,
                    "availability": str(new_provider.availability),
                    "email": new_provider.email,
                    "contact_number": new_provider.contact_number,
                    "work_experience": new_provider.work_experience,
                    "availability_hours": new_provider.availability_hours,
                    "password": new_provider.password
                })
            except Exception as se:
                print(f"Sheets DB error sync provider: {se}")
                
        log_auth_event("PROVIDER REGISTRATION", provider_reg.email, True, f"Provider ID: {new_provider.id}")
        return {"message": "Provider registered successfully", "provider_id": new_provider.id}
    except Exception as e:
        log_auth_event("PROVIDER REGISTRATION", provider_reg.email, False, str(e))
        raise HTTPException(status_code=500, detail=str(e))

@app.post("/login/user")
async def login_user(login_data: LoginRequest):
    for user in MOCK_USERS:
        if user.get("email") == login_data.email and user.get("password") == login_data.password:
            log_auth_event("USER LOGIN", login_data.email, True, f"User ID: {user.get('id')}")
            return {"message": "Login successful", "user_id": user.get("id"), "role": "user"}
    log_auth_event("USER LOGIN", login_data.email, False, "Invalid credentials")
    raise HTTPException(status_code=401, detail="Invalid credentials")

@app.post("/login/provider")
async def login_provider(login_data: LoginRequest):
    for provider in MOCK_PROVIDERS:
        if provider.email == login_data.email and provider.password == login_data.password:
            log_auth_event("PROVIDER LOGIN", login_data.email, True, f"Provider ID: {provider.id}")
            return {"message": "Login successful", "provider_id": provider.id, "role": "provider"}
    log_auth_event("PROVIDER LOGIN", login_data.email, False, "Invalid credentials")
    raise HTTPException(status_code=401, detail="Invalid credentials")

@app.post("/login/admin")
async def login_admin(login_data: LoginRequest):
    if login_data.email == "admin@aigineers.com" and login_data.password == "admin":
        log_auth_event("ADMIN LOGIN", login_data.email, True)
        return {"message": "Login successful", "role": "admin"}
    log_auth_event("ADMIN LOGIN", login_data.email, False, "Invalid credentials")
    raise HTTPException(status_code=401, detail="Invalid credentials")

@app.get("/providers")
async def get_providers():
    return MOCK_PROVIDERS

@app.post("/book")
async def manual_book(req: ManualBookingRequest):
    provider = None
    for p in MOCK_PROVIDERS:
        if p.id == req.provider_id:
            provider = p
            break
    if not provider:
        raise HTTPException(status_code=404, detail="Provider not found")
        
    booking_id = f"BK-{uuid.uuid4().hex[:8].upper()}"
    new_booking = {
        "id": booking_id,
        "user_id": req.user_id,
        "provider_id": req.provider_id,
        "service_type": provider.service_type,
        "booking_time": datetime.now().strftime("%Y-%m-%d %I:%M %p"),
        "estimated_arrival": "10:00 AM",
        "status": "Confirmed",
        "created_at": datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    }
    MOCK_BOOKINGS.append(new_booking)
    save_db()
    
    if sheets_db.active:
        try:
            sheets_db.add_booking(new_booking)
        except Exception as se:
            print(f"Sheets DB manual booking sync error: {se}")
            
    return {"message": "Booking successful", "booking": new_booking}

@app.get("/admin/dashboard", response_model=AdminStats)
async def get_admin_dashboard():
    try:
        stats = AdminStats(
            active_users=len(MOCK_USERS),
            active_providers=len(MOCK_PROVIDERS),
            active_bookings=len(MOCK_BOOKINGS),
            visitors=150 # Mock visitor count
        )
        return stats
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8000)
