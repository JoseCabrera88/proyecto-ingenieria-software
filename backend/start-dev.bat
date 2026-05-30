@echo off
set DATABASE_URL=postgresql://postgres:postgres@localhost:5432/taskmanager?schema=public
set JWT_SECRET=local_dev_secret
set PORT=3000
set FRONTEND_URL=http://localhost:5173
set NODE_ENV=development
npm run dev
