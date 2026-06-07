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


--------------------------------- ADDITIONALS , FUTURE FEATURES ---------------------------------------
# 🐾 PETHAVEN PRODUCT MODULES

## User Personas

A user may have one or more personas.

Examples:

* Pet Owner
* Veterinarian
* Breeder

Rules:

* Users are not limited to one persona.
* A veterinarian may also be a pet owner.
* A breeder may also be a veterinarian.
* Persona assignment must be flexible.

Tables:

user_profiles

id
user_id
profile_type

owner
vet
breeder

---

# 🏢 ORGANIZATIONS

Organizations represent real-world entities.

Examples:

* Veterinary Clinics
* Breeding Kennels
* Animal Shelters
* Grooming Centers
* Training Centers

Tables:

organizations

id
name
organization_type

vet_clinic
breeder_business
shelter
grooming
training

organization_users

id
organization_id
user_id
role

owner
admin
staff

Rules:

* Organizations are not community groups.
* Organizations may publish posts.
* Organizations may manage appointments.
* Organizations may have multiple members.

---

# 👥 COMMUNITIES

Communities are discussion groups.

Examples:

* Golden Retriever Lovers
* Shih Tzu Owners
* Pet Nutrition
* First Time Pet Owners
* Cat Health Tips

Tables:

communities

id
name
description
visibility

community_members

id
community_id
user_id
role

member
moderator
admin

community_posts

id
community_id
user_id
content

Rules:

* Users may join multiple communities.
* Communities are separate from organizations.
* Community content must support moderation.

---

# 📱 SOCIAL PLATFORM

## Global Feed

Users can:

* Create posts
* Like posts
* Comment
* Share
* Follow users

Tables:

posts
comments
likes
follows

---

## Organization Feed

Organizations may publish updates.

Examples:

* Clinic announcements
* Vaccination drives
* Breeding updates
* Adoption events

---

## Community Feed

Posts belong to communities.

Examples:

* Breed discussions
* Training advice
* Health discussions

---

# 🐶 PET PROFILES

Every pet has a social profile.

Features:

* Avatar
* Gallery
* Bio
* Breed
* Age
* Followers
* Milestones

Tables:

pets
pet_photos
pet_followers
pet_milestones

Examples:

First Vaccination
Birthday
Adoption Day
Weight Goal Reached

---

# 📅 PET TIMELINE

Every pet maintains a timeline.

Timeline Events:

* Vaccinations
* Vet Visits
* Weight Changes
* Grooming
* Milestones

Tables:

pet_timeline_events

Rules:

* Timeline should be automatically generated from system events.
* Users may manually add events.

---

# 🔔 SMART REMINDERS

Reminder Types:

* Vaccinations
* Deworming
* Medication
* Grooming
* Appointments

Tables:

reminders

Rules:

* Reminders must support push notifications.
* Reminders must support recurring schedules.

---

# 🏆 GAMIFICATION

Features:

* Badges
* Achievements
* Health Streaks
* Community Participation

Examples:

New Pet Parent
Vaccination Champion
Health Tracker
Community Helper

Tables:

badges
user_badges
pet_badges

Rules:

* Gamification should encourage engagement.
* No pay-to-win mechanics.

---

# 📊 PET HEALTH SCORE

Every pet receives a dynamic health score.

Factors:

* Vaccination status
* Weight trends
* Appointment compliance
* Medical history

Output:

0 - 100 Health Score

Tables:

pet_health_scores

Rules:

* Health score calculations must be configurable.
* Score generation should be asynchronous.

---

# 🤖 AI FEATURES

## AI Pet Assistant

Features:

* Health Q&A
* Care Recommendations
* Vaccination Guidance
* Nutrition Guidance

Architecture:

Mobile App
→ API Gateway
→ AI Service
→ Response

---

## AI Breed Recognition

Features:

* Breed Detection
* Mixed Breed Estimation
* Breed Confidence Score

Input:

Pet Image

Output:

Breed Prediction

---

## AI Health Insights

Features:

* Weight Trend Analysis
* Health Risk Analysis
* Vaccination Prediction
* Preventive Recommendations

Rules:

* AI must not provide medical diagnoses.
* AI must encourage veterinarian consultation.

---

## AI Diet Recommendation

Inputs:

* Breed
* Weight
* Age
* Activity Level

Outputs:

* Feeding Plan
* Calorie Estimate
* Nutrition Recommendations

---

# 🏥 VETERINARY SERVICES

## Appointments

Features:

* Booking
* Rescheduling
* Cancellation
* Vet Availability

Tables:

appointments
appointment_slots

---

## Teleconsultation

Future Feature

Features:

* Video Calls
* Chat Consultation
* Follow-Up Notes

Tables:

consultations

---

# 📍 PET-FRIENDLY DIRECTORY

Features:

* Veterinary Clinics
* Groomers
* Pet Hotels
* Pet Cafes
* Dog Parks
* Trainers

Tables:

locations
business_profiles

Future:

* Map Integration
* Ratings
* Reviews

---

# 🐾 LOST AND FOUND NETWORK

Features:

* Report Lost Pet
* Report Found Pet
* Community Alerts
* Geo Notifications

Tables:

lost_pets
found_pets

Rules:

* Prioritize location-based matching.
* Support image uploads.

---

# 🛒 MARKETPLACE (FUTURE)

Features:

* Pet Listings
* Adoption Listings
* Breeder Listings
* Product Marketplace

Tables:

marketplace_listings

Rules:

* Require moderation.
* Require organization verification for breeders.

---

# 📈 ANALYTICS

User Analytics:

* Active Users
* Community Engagement
* Retention Rate

Pet Analytics:

* Health Trends
* Weight Trends
* Vaccination Compliance

Business Analytics:

* Subscription Revenue
* Clinic Activity
* Marketplace Activity


-------------------------------- ADDITION ----------------------------------

# 🐕 PET CARE SERVICES (SITTERS & WALKERS)

## Overview

PetHaven supports a **pet care services marketplace** connecting pet owners with:

* Pet Sitters
* Dog Walkers
* Pet Boarders (future extension)
* In-home Care Providers

This module bridges **pet owners ↔ service providers** in a trusted ecosystem.

---

# 👤 SERVICE PROVIDER TYPES

## Pet Sitter

* In-home pet care
* Overnight stays
* Feeding and basic care

## Dog Walker

* Scheduled walks
* Exercise tracking
* GPS walk logging (future)

## Pet Care Provider (Extended)

* Boarding services
* Extended stays
* Specialized care (elderly pets, medical needs)

---

# 🏢 ORGANIZATION LINK

Service providers may belong to:

* Independent users (freelancers)
* Verified organizations (pet agencies)
* Veterinary clinics (optional expansion)

Examples:

* Independent Dog Walker
* Happy Paws Pet Care Services
* Freelance Pet Sitter

---

# 📅 CORE FEATURES

## 1. Service Listings

Providers can create listings:

* Service type (sitting / walking)
* Pricing (hourly / daily)
* Availability schedule
* Location coverage
* Experience level

---

## 2. Booking System

Pet owners can:

* Book services
* Select time slots
* Choose pets
* Pay (Stripe integration)
* Cancel or reschedule

Tables:

bookings
booking_items

---

## 3. Availability Management

Providers manage:

* Weekly schedule
* Time slots
* Blocked dates
* Capacity limits

Table:

availability

---

## 4. Ratings & Reviews

After each service:

* 1–5 star rating
* Written review
* Pet-specific feedback

Table:

service_reviews

---

## 5. Trust & Safety System

Features:

* Identity verification (future)
* Service provider approval system
* Report abuse / issues
* Booking history tracking

Rules:

* Only verified users can accept bookings
* Payments held until service completion (future escrow model)

---

# 🗺️ LOCATION-BASED MATCHING

System will match:

* Nearby sitters
* Nearby walkers
* Availability-based filtering

Future:

* Map integration
* Real-time tracking during walks

---

# 📊 SERVICE TRACKING (FUTURE)

Dog walking sessions can include:

* Start/stop tracking
* GPS route logging
* Duration tracking
* Distance walked

---

# 💰 MONETIZATION

Revenue streams:

* Commission per booking
* Featured listings
* Subscription for premium providers
* Clinic partnerships

---

# 🔁 RELATIONSHIP WITH EXISTING SYSTEM

Pet Sitters & Walkers integrate with:

* 🐶 Pet Profiles (assigned pets)
* 📅 Smart Reminders (feeding schedules, meds)
* 🏥 Vet Records (special care instructions)
* 💬 Messaging System (owner ↔ sitter communication)
* 💳 Stripe Billing (payments)

---

# 🚀 WHY THIS IS IMPORTANT

This module enables:

* Real-world utility (not just social)
* Marketplace revenue
* Daily engagement
* High retention use cases (walks, care schedules)
