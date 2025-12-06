# PowerShell Script to Test RideShare API

Write-Host "🚀 RideShare API Testing Script" -ForegroundColor Cyan
Write-Host "=================================" -ForegroundColor Cyan
Write-Host ""

# Base URL
$baseUrl = "http://localhost:8081"

# Step 1: Register User
Write-Host "1️⃣ Registering USER (john)..." -ForegroundColor Yellow
$userRegister = @{
    username = "john"
    password = "1234"
    role = "ROLE_USER"
} | ConvertTo-Json

try {
    $userRegResponse = Invoke-RestMethod -Uri "$baseUrl/api/auth/register" -Method Post -Body $userRegister -ContentType "application/json"
    Write-Host "✅ User registered successfully!" -ForegroundColor Green
    Write-Host "Token: $($userRegResponse.token.Substring(0,20))..." -ForegroundColor Gray
    $userToken = $userRegResponse.token
} catch {
    Write-Host "ℹ️ User might already exist, trying login..." -ForegroundColor Yellow
    
    # Login instead
    $userLogin = @{
        username = "john"
        password = "1234"
    } | ConvertTo-Json
    
    $userRegResponse = Invoke-RestMethod -Uri "$baseUrl/api/auth/login" -Method Post -Body $userLogin -ContentType "application/json"
    Write-Host "✅ User logged in successfully!" -ForegroundColor Green
    $userToken = $userRegResponse.token
}
Write-Host ""

# Step 2: Register Driver
Write-Host "2️⃣ Registering DRIVER (driver1)..." -ForegroundColor Yellow
$driverRegister = @{
    username = "driver1"
    password = "abcd"
    role = "ROLE_DRIVER"
} | ConvertTo-Json

try {
    $driverRegResponse = Invoke-RestMethod -Uri "$baseUrl/api/auth/register" -Method Post -Body $driverRegister -ContentType "application/json"
    Write-Host "✅ Driver registered successfully!" -ForegroundColor Green
    Write-Host "Token: $($driverRegResponse.token.Substring(0,20))..." -ForegroundColor Gray
    $driverToken = $driverRegResponse.token
} catch {
    Write-Host "ℹ️ Driver might already exist, trying login..." -ForegroundColor Yellow
    
    # Login instead
    $driverLogin = @{
        username = "driver1"
        password = "abcd"
    } | ConvertTo-Json
    
    $driverRegResponse = Invoke-RestMethod -Uri "$baseUrl/api/auth/login" -Method Post -Body $driverLogin -ContentType "application/json"
    Write-Host "✅ Driver logged in successfully!" -ForegroundColor Green
    $driverToken = $driverRegResponse.token
}
Write-Host ""

# Step 3: User Creates a Ride
Write-Host "3️⃣ User creating a ride..." -ForegroundColor Yellow
$createRide = @{
    pickupLocation = "Koramangala"
    dropLocation = "Indiranagar"
} | ConvertTo-Json

$headers = @{
    "Authorization" = "Bearer $userToken"
    "Content-Type" = "application/json"
}

$rideResponse = Invoke-RestMethod -Uri "$baseUrl/api/v1/rides" -Method Post -Body $createRide -Headers $headers
Write-Host "✅ Ride created successfully!" -ForegroundColor Green
Write-Host "Ride ID: $($rideResponse.id)" -ForegroundColor Gray
Write-Host "Status: $($rideResponse.status)" -ForegroundColor Gray
$rideId = $rideResponse.id
Write-Host ""

# Step 4: Driver Views Pending Rides
Write-Host "4️⃣ Driver viewing pending rides..." -ForegroundColor Yellow
$driverHeaders = @{
    "Authorization" = "Bearer $driverToken"
}

$pendingRides = Invoke-RestMethod -Uri "$baseUrl/api/v1/driver/rides/requests" -Method Get -Headers $driverHeaders
Write-Host "✅ Found $($pendingRides.Count) pending ride(s)" -ForegroundColor Green
foreach ($ride in $pendingRides) {
    Write-Host "  - Ride ID: $($ride.id) | From: $($ride.pickupLocation) To: $($ride.dropLocation)" -ForegroundColor Gray
}
Write-Host ""

# Step 5: Driver Accepts the Ride
Write-Host "5️⃣ Driver accepting ride..." -ForegroundColor Yellow
$acceptedRide = Invoke-RestMethod -Uri "$baseUrl/api/v1/driver/rides/$rideId/accept" -Method Post -Headers $driverHeaders
Write-Host "✅ Ride accepted!" -ForegroundColor Green
Write-Host "Status: $($acceptedRide.status)" -ForegroundColor Gray
Write-Host "Driver ID: $($acceptedRide.driverId)" -ForegroundColor Gray
Write-Host ""

# Step 6: View User's Rides
Write-Host "6️⃣ User viewing their rides..." -ForegroundColor Yellow
$userRides = Invoke-RestMethod -Uri "$baseUrl/api/v1/user/rides" -Method Get -Headers $headers
Write-Host "✅ Found $($userRides.Count) ride(s)" -ForegroundColor Green
foreach ($ride in $userRides) {
    Write-Host "  - Ride ID: $($ride.id) | Status: $($ride.status)" -ForegroundColor Gray
}
Write-Host ""

# Step 7: Complete the Ride
Write-Host "7️⃣ Completing the ride..." -ForegroundColor Yellow
$completedRide = Invoke-RestMethod -Uri "$baseUrl/api/v1/rides/$rideId/complete" -Method Post -Headers $headers
Write-Host "✅ Ride completed!" -ForegroundColor Green
Write-Host "Final Status: $($completedRide.status)" -ForegroundColor Gray
Write-Host ""

Write-Host "🎉 All tests completed successfully!" -ForegroundColor Cyan
Write-Host "=================================" -ForegroundColor Cyan
