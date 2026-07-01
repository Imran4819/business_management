# API cURL Reference

Use `curl.exe` in PowerShell so the `curl` alias does not redirect to `Invoke-WebRequest`.

Base URL used in all examples:

`https://business-management-ji66.onrender.com`

Notes:

- Replace `YOUR_JWT_TOKEN`, `CLIENT_ID`, and `ID` with real values from your API.
- Tenant-scoped routes use `/client/:client_id/...` in the route path (with their respective backend feature prefix).
- Protected routes need `Authorization: Bearer YOUR_JWT_TOKEN`.

---

## Auth

### Signup
```powershell
curl.exe -X POST "https://business-management-ji66.onrender.com/auth/signup" `
  -H "Content-Type: application/json" `
  -d '{
    "name": "John Doe",
    "email": "john@example.com",
    "password": "Secret123!",
    "phone": "9876543210",
    "role": "businessowner",
    "client_id": "CLIENT_ID"
  }'
```

### Verify OTP
```powershell
curl.exe -X POST "https://business-management-ji66.onrender.com/auth/verify-otp" `
  -H "Content-Type: application/json" `
  -d '{
    "email": "john@example.com",
    "otp": "123456"
  }'
```

### Resend OTP
```powershell
curl.exe -X POST "https://business-management-ji66.onrender.com/auth/resend-otp" `
  -H "Content-Type: application/json" `
  -d '{
    "email": "john@example.com"
  }'
```

### Reset Password
```powershell
curl.exe -X POST "https://business-management-ji66.onrender.com/auth/reset-password" `
  -H "Content-Type: application/json" `
  -d '{
    "email": "john@example.com",
    "newPassword": "NewSecret123!"
  }'
```

### Generate OTP
```powershell
curl.exe -X POST "https://business-management-ji66.onrender.com/auth/generate-otp" `
  -H "Content-Type: application/json" `
  -d '{
    "phone": "9876543210",
    "client_id": "CLIENT_ID"
  }'
```

### Login
```powershell
curl.exe -X POST "https://business-management-ji66.onrender.com/auth/login" `
  -H "Content-Type: application/json" `
  -d '{
    "email": "john@example.com",
    "password": "Secret123!"
  }'
```

### Change Phone Request
```powershell
curl.exe -X POST "https://business-management-ji66.onrender.com/auth/changephone" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN" `
  -H "Content-Type: application/json" `
  -d '{
    "phone": "9876543210"
  }'
```

### Verify Change Phone
```powershell
curl.exe -X POST "https://business-management-ji66.onrender.com/auth/verifychangephone" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN" `
  -H "Content-Type: application/json" `
  -d '{
    "otp": "123456"
  }'
```

---

## Client Management

### Create Client
```powershell
curl.exe -X POST "https://business-management-ji66.onrender.com/client/clients" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN" `
  -H "Content-Type: application/json" `
  -d '{
    "name": "Green Farms Pvt Ltd",
    "email": "admin@greenfarms.com",
    "phone": "9876543210",
    "address": "123 Market Road",
    "city": "Mumbai",
    "status": "active"
  }'
```

### Get All Clients
```powershell
curl.exe -X GET "https://business-management-ji66.onrender.com/client/clients" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Filter Clients
```powershell
curl.exe -X GET "https://business-management-ji66.onrender.com/client/clients?name=Green&status=active" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Get Client By ID
```powershell
curl.exe -X GET "https://business-management-ji66.onrender.com/client/clients/CLIENT_ID" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Update Client
```powershell
curl.exe -X PUT "https://business-management-ji66.onrender.com/client/clients/CLIENT_ID" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN" `
  -H "Content-Type: application/json" `
  -d '{
    "name": "Green Farms Updated",
    "email": "admin@greenfarms.com",
    "phone": "9876543210",
    "address": "456 New Street",
    "city": "Mumbai",
    "status": "active"
  }'
```

### Delete Client
```powershell
curl.exe -X DELETE "https://business-management-ji66.onrender.com/client/clients/CLIENT_ID" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

---

## User Profiles

### Create User
```powershell
curl.exe -X POST "https://business-management-ji66.onrender.com/userprofile/client/CLIENT_ID/users" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN" `
  -H "Content-Type: application/json" `
  -d '{
    "fullName": "Ravi Kumar",
    "email": "ravi@example.com",
    "mobileNumber": "9876543210",
    "password": "Secret123!",
    "confirmPassword": "Secret123!"
  }'
```

### Get All Users
```powershell
curl.exe -X GET "https://business-management-ji66.onrender.com/userprofile/client/CLIENT_ID/users" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Get User By ID
```powershell
curl.exe -X GET "https://business-management-ji66.onrender.com/userprofile/client/CLIENT_ID/users/USER_ID" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Update User
```powershell
curl.exe -X PUT "https://business-management-ji66.onrender.com/userprofile/client/CLIENT_ID/users/USER_ID" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN" `
  -H "Content-Type: application/json" `
  -d '{
    "fullName": "Ravi Kumar",
    "email": "ravi@example.com",
    "mobileNumber": "9876543210",
    "password": "Secret123!",
    "confirmPassword": "Secret123!"
  }'
```

### Delete User
```powershell
curl.exe -X DELETE "https://business-management-ji66.onrender.com/userprofile/client/CLIENT_ID/users/USER_ID" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

---

## Vehicles

### Create Vehicle
```powershell
curl.exe -X POST "https://business-management-ji66.onrender.com/vehicle/client/CLIENT_ID/vehicles" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN" `
  -H "Content-Type: application/json" `
  -d '{
    "vehicle_number": "MH12AB1234",
    "vehicle_type": "CAR",
    "brand": "Toyota",
    "model": "Innova",
    "owner_name": "Amit Sharma",
    "owner_phone": "9876543210",
    "fuel_type": "DIESEL",
    "insurance_number": "INS-12345",
    "insurance_expiry": "2027-07-01T00:00:00.000Z",
    "rc_number": "RC-998877",
    "pollution_expiry": "2026-12-31T00:00:00.000Z",
    "color": "White"
  }'
```

### Get All Vehicles
```powershell
curl.exe -X GET "https://business-management-ji66.onrender.com/vehicle/client/CLIENT_ID/vehicles" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Filter Vehicles
```powershell
curl.exe -X GET "https://business-management-ji66.onrender.com/vehicle/client/CLIENT_ID/vehicles?owner_name=Amit" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Get Vehicle By ID
```powershell
curl.exe -X GET "https://business-management-ji66.onrender.com/vehicle/client/CLIENT_ID/vehicles/VEHICLE_ID" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Update Vehicle
```powershell
curl.exe -X PUT "https://business-management-ji66.onrender.com/vehicle/client/CLIENT_ID/vehicles/VEHICLE_ID" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN" `
  -H "Content-Type: application/json" `
  -d '{
    "vehicle_number": "MH12AB1234",
    "vehicle_type": "CAR",
    "brand": "Toyota",
    "model": "Innova",
    "owner_name": "Amit Sharma",
    "owner_phone": "9876543210",
    "fuel_type": "DIESEL",
    "insurance_number": "INS-12345",
    "insurance_expiry": "2027-07-01T00:00:00.000Z",
    "rc_number": "RC-998877",
    "pollution_expiry": "2026-12-31T00:00:00.000Z",
    "color": "White"
  }'
```

### Delete Vehicle
```powershell
curl.exe -X DELETE "https://business-management-ji66.onrender.com/vehicle/client/CLIENT_ID/vehicles/VEHICLE_ID" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

---

## Drivers

### Create Driver
```powershell
curl.exe -X POST "https://business-management-ji66.onrender.com/driver/client/CLIENT_ID/drivers" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN" `
  -H "Content-Type: application/json" `
  -d '{
    "name": "Suresh Kumar",
    "phone_number": "9876543210",
    "email": "suresh@example.com",
    "address": "Pune",
    "license_number": "DL-1234567890"
  }'
```

### Get All Drivers
```powershell
curl.exe -X GET "https://business-management-ji66.onrender.com/driver/client/CLIENT_ID/drivers" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Filter Drivers
```powershell
curl.exe -X GET "https://business-management-ji66.onrender.com/driver/client/CLIENT_ID/drivers?name=Suresh" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Get Driver By ID
```powershell
curl.exe -X GET "https://business-management-ji66.onrender.com/driver/client/CLIENT_ID/drivers/DRIVER_ID" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Update Driver
```powershell
curl.exe -X PUT "https://business-management-ji66.onrender.com/driver/client/CLIENT_ID/drivers/DRIVER_ID" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN" `
  -H "Content-Type: application/json" `
  -d '{
    "name": "Suresh Kumar",
    "phone_number": "9876543210",
    "email": "suresh@example.com",
    "address": "Pune",
    "license_number": "DL-1234567890",
    "status": "ACTIVE"
  }'
```

### Delete Driver
```powershell
curl.exe -X DELETE "https://business-management-ji66.onrender.com/driver/client/CLIENT_ID/drivers/DRIVER_ID" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

---

## Trips

### Create Trip
```powershell
curl.exe -X POST "https://business-management-ji66.onrender.com/trip/client/CLIENT_ID/trips" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN" `
  -H "Content-Type: application/json" `
  -d '{
    "trip_date": "2026-07-01T08:30:00.000Z",
    "trip_location": "Jaipur",
    "driver_id": "DRIVER_ID",
    "vehicle_id": "VEHICLE_ID",
    "number_of_trays": 50
  }'
```

### Get All Trips
```powershell
curl.exe -X GET "https://business-management-ji66.onrender.com/trip/client/CLIENT_ID/trips" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Filter Trips
```powershell
curl.exe -X GET "https://business-management-ji66.onrender.com/trip/client/CLIENT_ID/trips?trip_location=Jaipur&driver_name=Suresh&vehicle_number=MH12AB1234" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Get Trip By ID
```powershell
curl.exe -X GET "https://business-management-ji66.onrender.com/trip/client/CLIENT_ID/trips/TRIP_ID" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Update Trip
```powershell
curl.exe -X PUT "https://business-management-ji66.onrender.com/trip/client/CLIENT_ID/trips/TRIP_ID" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN" `
  -H "Content-Type: application/json" `
  -d '{
    "trip_date": "2026-07-02T08:30:00.000Z",
    "trip_location": "Delhi",
    "driver_id": "DRIVER_ID",
    "vehicle_id": "VEHICLE_ID",
    "number_of_trays": 60,
    "status": "IN_PROGRESS"
  }'
```

### Delete Trip
```powershell
curl.exe -X DELETE "https://business-management-ji66.onrender.com/trip/client/CLIENT_ID/trips/TRIP_ID" `
  -H "Authorization: Bearer <YOUR_TOKEN>"
```

### Trips By Month
```powershell
curl.exe -X GET "https://business-management-ji66.onrender.com/trip/client/CLIENT_ID/trips/monthly?month=7&year=2026&page=1&limit=10&driver_id=DRIVER_ID" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

---

## Expenses

### Create Expense
```powershell
curl.exe -X POST "https://business-management-ji66.onrender.com/expense/client/CLIENT_ID/expenses" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN" `
  -H "Content-Type: application/json" `
  -d '{
    "expense_name": "Fuel",
    "price": 2500.5,
    "date": "2026-07-01T00:00:00.000Z",
    "created_by": "Admin",
    "updated_by": "Admin"
  }'
```

### Get All Expenses
```powershell
curl.exe -X GET "https://business-management-ji66.onrender.com/expense/client/CLIENT_ID/expenses" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Filter Expenses
```powershell
curl.exe -X GET "https://business-management-ji66.onrender.com/expense/client/CLIENT_ID/expenses?expense_name=Fuel" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Get Expense By ID
```powershell
curl.exe -X GET "https://business-management-ji66.onrender.com/expense/client/CLIENT_ID/expenses/EXPENSE_ID" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Update Expense
```powershell
curl.exe -X PUT "https://business-management-ji66.onrender.com/expense/client/CLIENT_ID/expenses/EXPENSE_ID" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN" `
  -H "Content-Type: application/json" `
  -d '{
    "expense_name": "Fuel",
    "price": 2600.0,
    "date": "2026-07-02T00:00:00.000Z",
    "updated_by": "Admin"
  }'
```

### Delete Expense
```powershell
curl.exe -X DELETE "https://business-management-ji66.onrender.com/expense/client/CLIENT_ID/expenses/EXPENSE_ID" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

---

## Map

### Search City
```powershell
curl.exe -X GET "https://business-management-ji66.onrender.com/map/client/CLIENT_ID/search?city=Delhi" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Open City On Map
```powershell
curl.exe -X GET "https://business-management-ji66.onrender.com/map/client/CLIENT_ID/open?city=Delhi" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

---

## Egg Farm

### Dashboard
```powershell
curl.exe -X GET "https://business-management-ji66.onrender.com/egg-farm/client/CLIENT_ID/dashboard" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Get All Sheds
```powershell
curl.exe -X GET "https://business-management-ji66.onrender.com/egg-farm/client/CLIENT_ID/sheds" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Create Shed
```powershell
curl.exe -X POST "https://business-management-ji66.onrender.com/egg-farm/client/CLIENT_ID/sheds" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN" `
  -H "Content-Type: application/json" `
  -d '{
    "name": "Shed D",
    "active_birds": 3000,
    "sick_birds": 2,
    "mortality_count": 0,
    "temperature": 26.0,
    "humidity": 60.0,
    "feed_availability_pct": 90.0,
    "water_flow_ok": true,
    "worker_id": "WORKER_ID"
  }'
```

### Update Bird Status
```powershell
curl.exe -X PUT "https://business-management-ji66.onrender.com/egg-farm/client/CLIENT_ID/sheds/SHED_ID/status" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN" `
  -H "Content-Type: application/json" `
  -d '{
    "sickCount": 5,
    "mortalityCount": 2
  }'
```

### Assign Worker To Shed
```powershell
curl.exe -X PUT "https://business-management-ji66.onrender.com/egg-farm/client/CLIENT_ID/sheds/SHED_ID/assign-worker" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN" `
  -H "Content-Type: application/json" `
  -d '{
    "workerId": "WORKER_ID"
  }'
```

### Get Production Logs
```powershell
curl.exe -X GET "https://business-management-ji66.onrender.com/egg-farm/client/CLIENT_ID/production" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Create Production Log
```powershell
curl.exe -X POST "https://business-management-ji66.onrender.com/egg-farm/client/CLIENT_ID/production" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN" `
  -H "Content-Type: application/json" `
  -d '{
    "shedId": "SHED_ID",
    "eggsCollected": 4500,
    "feedConsumedKg": 640.5,
    "waterConsumedL": 1250.0,
    "notes": "Morning collection"
  }'
```

### Get Inventory
```powershell
curl.exe -X GET "https://business-management-ji66.onrender.com/egg-farm/client/CLIENT_ID/inventory" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Filter Inventory
```powershell
curl.exe -X GET "https://business-management-ji66.onrender.com/egg-farm/client/CLIENT_ID/inventory?name=Feed" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Replenish Inventory Item
```powershell
curl.exe -X POST "https://business-management-ji66.onrender.com/egg-farm/client/CLIENT_ID/inventory/INVENTORY_ID/replenish" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN" `
  -H "Content-Type: application/json" `
  -d '{
    "quantity": 2000
  }'
```

### Get Sales
```powershell
curl.exe -X GET "https://business-management-ji66.onrender.com/egg-farm/client/CLIENT_ID/sales" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Filter Sales
```powershell
curl.exe -X GET "https://business-management-ji66.onrender.com/egg-farm/client/CLIENT_ID/sales?buyerName=Sunrise" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Create Sale
```powershell
curl.exe -X POST "https://business-management-ji66.onrender.com/egg-farm/client/CLIENT_ID/sales" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN" `
  -H "Content-Type: application/json" `
  -d '{
    "buyerName": "Sunrise Bakeries",
    "quantityEggs": 3000,
    "pricePerEgg": 0.12,
    "paymentStatus": "paid",
    "notes": "Weekly bulk order"
  }'
```

### Get Alerts
```powershell
curl.exe -X GET "https://business-management-ji66.onrender.com/egg-farm/client/CLIENT_ID/alerts" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Mark Alert As Read
```powershell
curl.exe -X PUT "https://business-management-ji66.onrender.com/egg-farm/client/CLIENT_ID/alerts/ALERT_ID/read" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Mark All Alerts As Read
```powershell
curl.exe -X POST "https://business-management-ji66.onrender.com/egg-farm/client/CLIENT_ID/alerts/read-all" `
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

---

## Common Values

- **Client status**: `active` | `inactive`
- **Vehicle type**: `CAR` | `BIKE` | `TRUCK` | `BUS` | `OTHER`
- **Fuel type**: `PETROL` | `DIESEL` | `CNG` | `ELECTRIC`
- **Trip status**: `PENDING` | `IN_PROGRESS` | `COMPLETED`
- **Payment status**: `paid` | `pending`
- **Inventory category**: `feed` | `egg` | `medicine` | `general`
- **Alert severity**: `low` | `medium` | `high`
- **Alert type**: `productionDrop` | `lowFeed` | `highTemp` | `vaccineDue`
- **User role**: `superadmin` | `admin` | `businessowner` | `worker`
