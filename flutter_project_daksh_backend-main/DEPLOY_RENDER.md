# Deploying FastAPI Backend to Render

## Quick Deploy Steps

### 1. Push Your Code to GitHub

Make sure your backend code is in a GitHub repository:

```bash
cd c:\React\flutter_proj\backend
git init
git add .
git commit -m "Initial commit - Medical Symptom Analyzer API"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPO.git
git push -u origin main
```

### 2. Deploy on Render

1. Go to [Render Dashboard](https://dashboard.render.com/)
2. Click **"New +"** → **"Web Service"**
3. Connect your GitHub repository
4. Configure the service:

   **Basic Settings:**

   - **Name**: `medical-symptom-api` (or any name you prefer)
   - **Region**: Choose closest to you
   - **Branch**: `main`
   - **Root Directory**: (leave empty or use `backend` if repo includes other folders)
   - **Runtime**: `Python 3`
   - **Build Command**: `pip install -r requirements.txt`
   - **Start Command**: `uvicorn api.main:app --host 0.0.0.0 --port $PORT`

   **Instance Type:**

   - Choose **Free** tier for testing (sleeps after 15 min of inactivity)
   - Or **Starter** ($7/month) for always-on service

### 3. Add Environment Variables

In Render dashboard, go to **Environment** tab and add:

```
GEMINI_API_KEY=your_actual_gemini_api_key_here
RATE_LIMIT_PER_MIN=60
```

### 4. Deploy

Click **"Create Web Service"** - Render will automatically:

- Install dependencies
- Start your FastAPI server
- Provide a URL like: `https://medical-symptom-api.onrender.com`

### 5. Test Your Deployment

Once deployed, test the endpoint:

```bash
# Health check
curl https://your-app-name.onrender.com/health

# Test AI endpoint
curl -X POST https://your-app-name.onrender.com/api/v1/ai/reply \
  -H "Content-Type: application/json" \
  -d '{"prompt": "I have a headache and fever", "max_tokens": 200}'
```

## Render Configuration Files Included

- ✅ `requirements.txt` - Python dependencies
- ✅ `Procfile` - Process configuration (optional on Render)
- ✅ `build.sh` - Build script (optional)
- ✅ `runtime.txt` - Python version specification

## Important Notes

### Free Tier Limitations

- Service spins down after 15 minutes of inactivity
- First request after sleep takes ~30 seconds to wake up
- 750 hours/month free compute time

### Paid Tier Benefits ($7/month)

- Always running (no cold starts)
- Better performance
- Custom domains
- More compute resources

## Update Your Flutter App

After deployment, update your Flutter app's API endpoint:

```dart
// In your ai_service.dart
final String baseUrl = 'https://your-app-name.onrender.com';
```

## Monitoring

- View logs in Render Dashboard → Your Service → **Logs** tab
- Monitor health: `https://your-app-name.onrender.com/health`

## Troubleshooting

**503 Service Unavailable on Free Tier:**

- Service is waking up from sleep
- Wait 30 seconds and retry
- Consider upgrading to paid tier

**API Key Issues:**

- Verify environment variables in Render dashboard
- Check logs for "GEMINI_API_KEY not configured" errors

**CORS Errors from Flutter:**

- Backend already has CORS enabled for all origins
- For production, update `allow_origins` in `api/main.py`

## Next Steps After Deployment

1. Get your Render URL: `https://your-app-name.onrender.com`
2. Test all endpoints
3. Update Flutter app with production URL
4. (Optional) Set up custom domain in Render dashboard
