# PetHaven Engineering Guidelines (Enterprise SaaS)

## 🧠 Project Overview

PetHaven is a multi-tenant, health-first SaaS platform for pet owners, veterinarians, and breeders.

System Components:
- Flutter Mobile App (Frontend)
- Laravel API Gateway (Backend)
- MySQL Database
- Redis (cache, queues, pub/sub)
- WebSockets (real-time chat)
- Stripe (subscriptions)
- Kubernetes (deployment)
- Event-driven microservices
- AI services (pet health insights)

---

# 🧱 ARCHITECTURE OVERVIEW

Frontend:
- Flutter (Material 3, Riverpod, go_router)

Backend:
- Laravel (API Gateway / Core Service)

Microservices:
- Auth Service
- Pet Service
- Community Service
- Chat Service
- Billing Service
- AI Service

Infrastructure:
- Docker
- Kubernetes
- NGINX Ingress
- Redis
- MySQL

---

# 🏢 MULTI-TENANCY (CORE RULE)

- Each organization is a tenant
- Users can belong to multiple organizations
- ALL business data must include `organization_id`

---

## Core Tables

users  
organizations  
organization_users  

pets  
posts  
comments  
pet_health_records  

conversations  
messages  

subscriptions  
plans  

permissions  
role_permissions  

---

# 🗄️ DATABASE RULES

- Use foreign keys with cascadeOnDelete
- Index all foreign keys
- Use timestamps
- Normalize data properly
- No duplicated business logic in DB

---

# 🔐 ROLE-BASED ACCESS CONTROL (ACL)

## Roles
- owner
- vet
- breeder
- admin

## Permissions
- create_pet
- update_pet
- delete_pet
- create_post
- delete_post
- manage_users

## Rules
- Use permissions, not hardcoded roles
- Enforce via middleware/policies
- Never trust frontend authorization

---

# 💳 BILLING (STRIPE)

## Rules

- Use Stripe for subscriptions
- Store:
  - stripe_customer_id
  - stripe_subscription_id
- Use webhooks for updates
- Do NOT trust frontend billing

---

## Subscription Flow

1. Create organization
2. Create Stripe customer
3. Subscribe to plan
4. Store subscription locally
5. Listen to Stripe webhooks

---

# 💬 REAL-TIME CHAT

## Stack

- Laravel WebSockets / Pusher
- Redis pub/sub

## Tables

conversations  
conversation_participants  
messages  

## Rules

- Use WebSockets (NO polling)
- Broadcast events
- Support:
  - real-time messaging
  - typing indicators (future)
  - read receipts (future)

---

# ⚡ EVENT-DRIVEN ARCHITECTURE

## Events

- UserRegistered
- PetCreated
- SubscriptionActivated
- MessageSent

## Flow

Service → Event → Queue (Redis) → Consumers

## Rules

- Loose coupling between services
- No direct DB sharing across services
- Use async processing

---

# 🤖 AI PET HEALTH INSIGHTS

## Purpose

- Analyze pet health data
- Provide recommendations
- Detect anomalies

## Features

- Weight trend analysis
- Vaccination reminders
- Breed-specific health risks
- Diet suggestions

## Architecture

Flutter → API → AI Service → Response

## Rules

- AI must be modular
- Use async processing
- Do not block main API

---

# ☸️ KUBERNETES DEPLOYMENT

## Requirements

- All services must be Dockerized
- Use Kubernetes for orchestration

## Resources

- Deployment
- Service
- Ingress (NGINX)
- ConfigMap
- Secret

## Rules

- Use replicas (horizontal scaling)
- Use readiness & liveness probes
- No hardcoded configs

---

# 🔁 CI/CD (GITHUB ACTIONS)

## Requirements

- Auto-deploy on push to main
- Separate pipelines:
  - Backend
  - Frontend

## Backend Pipeline

- Install dependencies
- Run tests
- Build Docker image
- Push to registry
- Deploy to Kubernetes

## Rules

- Tests must pass before deploy
- Use secrets securely
- Version Docker images

---

# 📱 FRONTEND (FLUTTER)

## Stack

- Flutter (latest)
- Material 3
- Riverpod
- go_router
- http
- flutter_dotenv
- flutter_secure_storage

---

## Architecture

lib/
 ├── core/
 ├── data/
 ├── domain/
 ├── presentation/

---

## Rules

- UI must not call API directly
- Use providers → usecases → repositories
- Store tokens securely
- Handle loading & error states

---

## Navigation

- BottomNavigationBar (4 tabs):
  - Home
  - Discover
  - Community
  - Profile
- Use IndexedStack

---

# 🧩 MONOREPO STRUCTURE
pethaven/
├── apps/
│ ├── mobile/ # Flutter
│ ├── api/ # Laravel API Gateway
│
├── services/
│ ├── auth-service/
│ ├── pet-service/
│ ├── chat-service/
│ ├── billing-service/
│ ├── ai-service/
│
├── infrastructure/
│ ├── kubernetes/
│ ├── docker/
│ ├── nginx/
│
├── packages/
│ ├── shared/
│
├── .github/workflows/
├── CLAUDE.md


---

# 🔐 SECURITY RULES

- No direct DB access from frontend
- Validate all inputs
- Use authentication middleware
- Encrypt sensitive data
- Use HTTPS everywhere
- Store secrets in secure storage

---

# 🚀 SCALABILITY STRATEGY

- Horizontal scaling via Kubernetes
- Use Redis for caching & queues
- Use event-driven architecture
- Use CDN for media assets
- Break into microservices when needed

---

# ❌ PROHIBITED PRACTICES

- Direct MySQL access from Flutter
- Business logic inside controllers
- Hardcoded API URLs
- Ignoring error handling
- Tight coupling between services

---

# 🎯 FINAL GOAL

Build a:

- Scalable
- Secure
- Multi-tenant
- Cloud-native
- AI-enabled SaaS platform

for PetHaven.

---

# 📌 AI OUTPUT RULE

Always generate:

- Production-ready code
- Clean architecture
- Complete implementations
- No shortcuts
- No deprecated APIs
