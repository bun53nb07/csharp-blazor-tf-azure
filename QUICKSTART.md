# Quick Start Guide - Blazor WebAssembly + ASP.NET Core API

This guide will help you get the Hello World Blazor application up and running in minutes.

## ⚡ 5-Minute Setup

### Step 1: Verify Prerequisites (1 minute)

```bash
# Check .NET version (need 8.0 or later)
dotnet --version

# Should output: 8.0.x or higher
```

If you don't have .NET 8.0, download it from: https://dotnet.microsoft.com/download/dotnet/8.0

### Step 2: Create Project Structure (2 minutes)

```bash
# Create solution and projects
dotnet new sln -n HelloWorldBlazor

# Create the three projects
dotnet new classlib -n HelloWorldBlazor.Shared -o src/HelloWorldBlazor.Shared
dotnet new webapi -n HelloWorldBlazor.Api -o src/HelloWorldBlazor.Api
dotnet new blazorwasm -n HelloWorldBlazor.Client -o src/HelloWorldBlazor.Client

# Add projects to solution
dotnet sln add src/HelloWorldBlazor.Shared/HelloWorldBlazor.Shared.csproj
dotnet sln add src/HelloWorldBlazor.Api/HelloWorldBlazor.Api.csproj
dotnet sln add src/HelloWorldBlazor.Client/HelloWorldBlazor.Client.csproj

# Add project references
dotnet add src/HelloWorldBlazor.Api/HelloWorldBlazor.Api.csproj reference src/HelloWorldBlazor.Shared/HelloWorldBlazor.Shared.csproj
dotnet add src/HelloWorldBlazor.Client/HelloWorldBlazor.Client.csproj reference src/HelloWorldBlazor.Shared/HelloWorldBlazor.Shared.csproj
```

### Step 3: Run the Application (2 minutes)

Open two terminal windows:

**Terminal 1 - API:**
```bash
cd src/HelloWorldBlazor.Api
dotnet run
```

**Terminal 2 - Client:**
```bash
cd src/HelloWorldBlazor.Client
dotnet run
```

### Step 4: Open in Browser

Navigate to: **https://localhost:7002** (or the URL shown in Terminal 2)

🎉 **You should see the Blazor application running!**

---

## 🎯 What You'll See

### Default Blazor Template Pages

The initial setup includes these pages:

1. **Home** - Welcome page
2. **Counter** - Interactive counter demo
3. **Weather** - Sample data display

### After Full Implementation

Once you implement all the code from `TECHNICAL_SPEC.md`, you'll have:

1. **Basic Hello World** - Simple static greeting
2. **Interactive Hello World** - Name input with language selection
3. **API Demo** - Three API integration examples
4. **Counter** - Classic Blazor counter

---

## 📋 Implementation Checklist

Use this checklist to track your progress:

### Phase 1: Shared Models ✅
- [ ] Create `HelloWorldMessage.cs` in Shared project
- [ ] Create `GreetingRequest.cs` in Shared project
- [ ] Build Shared project: `dotnet build src/HelloWorldBlazor.Shared`

### Phase 2: API Implementation ✅
- [ ] Update `Program.cs` with CORS configuration
- [ ] Create `HelloWorldController.cs` in Controllers folder
- [ ] Update `launchSettings.json` with correct ports
- [ ] Test API: Open https://localhost:7001/swagger
- [ ] Verify endpoints return data

### Phase 3: Blazor Client Service ✅
- [ ] Create `Services` folder in Client project
- [ ] Create `HelloWorldService.cs`
- [ ] Update `Program.cs` to register service
- [ ] Configure HttpClient with API base address

### Phase 4: Blazor Pages ✅
- [ ] Create `Index.razor` (Basic Hello World)
- [ ] Create `Interactive.razor` (Interactive demo)
- [ ] Create `ApiDemo.razor` (API integration)
- [ ] Update `NavMenu.razor` with navigation links

### Phase 5: Testing ✅
- [ ] Test Basic page loads
- [ ] Test Interactive page accepts input
- [ ] Test API Demo fetches data successfully
- [ ] Verify no CORS errors in browser console
- [ ] Check all navigation links work

---

## 🔍 Verification Commands

### Check if API is Running
```bash
curl https://localhost:7001/api/helloworld
```

Expected output:
```json
{
  "message": "Hello, World!",
  "language": "en",
  "timestamp": "2026-06-02T...",
  "recipientName": null
}
```

### Check if Client is Running
Open browser to: https://localhost:7002

You should see the Blazor application with navigation menu.

### Check for Build Errors
```bash
# Build entire solution
dotnet build

# Should output: Build succeeded. 0 Warning(s). 0 Error(s).
```

---

## 🚨 Common Issues & Quick Fixes

### Issue: Port Already in Use

**Error:** `Address already in use`

**Fix:**
```bash
# Windows - Find and kill process
netstat -ano | findstr :7001
taskkill /PID <process_id> /F

# macOS/Linux - Kill process
lsof -ti:7001 | xargs kill -9
```

### Issue: CORS Error

**Error:** `Access to fetch at 'https://localhost:7001/api/helloworld' from origin 'https://localhost:7002' has been blocked by CORS policy`

**Fix:**
1. Ensure API `Program.cs` has CORS configuration
2. Verify client URL matches CORS policy
3. Restart API after changes

### Issue: Cannot Find API

**Error:** `Failed to fetch` or `404 Not Found`

**Fix:**
1. Verify API is running: Open https://localhost:7001/swagger
2. Check HttpClient BaseAddress in Client `Program.cs`
3. Ensure both projects are running

### Issue: Build Errors

**Error:** Various build errors

**Fix:**
```bash
# Clean and restore
dotnet clean
dotnet restore
dotnet build
```

---

## 📁 File Creation Order

Follow this order for smooth implementation:

1. **Shared Models** (No dependencies)
   - `HelloWorldMessage.cs`
   - `GreetingRequest.cs`

2. **API** (Depends on Shared)
   - `Program.cs` (CORS + DI)
   - `HelloWorldController.cs`
   - `launchSettings.json`

3. **Client Service** (Depends on Shared)
   - `HelloWorldService.cs`
   - Update `Program.cs`

4. **Client Pages** (Depends on Service)
   - `Index.razor`
   - `Interactive.razor`
   - `ApiDemo.razor`
   - `NavMenu.razor`

---

## 🎓 Learning Path

### Beginner
1. Start with `Index.razor` - understand basic Blazor syntax
2. Move to `Interactive.razor` - learn data binding and events
3. Study `ApiDemo.razor` - understand async/await and HTTP calls

### Intermediate
1. Examine `HelloWorldService.cs` - learn service patterns
2. Review `Program.cs` files - understand DI and configuration
3. Study `HelloWorldController.cs` - learn API design

### Advanced
1. Implement authentication
2. Add database integration
3. Create unit tests
4. Deploy to cloud

---

## 📚 Next Steps After Setup

1. **Explore the Code**
   - Read through `TECHNICAL_SPEC.md` for detailed implementation
   - Review `PLAN.md` for architecture overview
   - Check `README.md` for comprehensive documentation

2. **Customize**
   - Add your own pages
   - Create new API endpoints
   - Modify styling

3. **Extend**
   - Add authentication
   - Integrate database
   - Implement real-time features with SignalR

4. **Deploy**
   - Azure App Service
   - Docker containers
   - Static web hosting (for Blazor WASM)

---

## 💡 Pro Tips

1. **Use Multiple Terminals**: Keep API and Client running in separate terminals for easy monitoring

2. **Enable Hot Reload**: .NET 8 supports hot reload - your changes appear without restart

3. **Use Browser DevTools**: F12 in browser to see network requests and console logs

4. **Check Swagger**: Always verify API endpoints work in Swagger before testing in Blazor

5. **Watch for CORS**: Most issues are CORS-related - check browser console first

6. **Use Breakpoints**: Set breakpoints in both API and Client for debugging

---

## 🎯 Success Criteria

You've successfully set up the project when:

✅ API runs on https://localhost:7001  
✅ Swagger UI loads at https://localhost:7001/swagger  
✅ Client runs on https://localhost:7002  
✅ No CORS errors in browser console  
✅ All pages load without errors  
✅ API calls return data successfully  

---

## 📞 Need Help?

1. Check `README.md` Troubleshooting section
2. Review `TECHNICAL_SPEC.md` for implementation details
3. Consult `PLAN.md` for architecture questions
4. Check official Blazor documentation: https://docs.microsoft.com/aspnet/core/blazor/

---

**Ready to code? Switch to Code mode to start implementation! 🚀**