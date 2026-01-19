# aws-cognito-api-secure-rest-api
Secure REST API using Amazon API Gateway, Amazon Cognito User Pools, and AWS Lambda.

Markdown
# Securing a REST API with Amazon API Gateway and Amazon Cognito

This project demonstrates how to secure a REST API using **Amazon API Gateway** integrated with **Amazon Cognito User Pools**, backed by an **AWS Lambda** function.

## 🚀 Overview
You will:
- Create a Cognito User Pool & User Pool Client
- Create a Test User
- Deploy a Lambda backend
- Secure the API using Cognito Authorizer
- Test API access using JWT Tokens

## 🧱 Architecture
1. Cognito User Pool (Authentication)
2. Lambda Backend (Business Logic)
3. API Gateway (Routing + Authorization)
4. Cognito Authorizer (JWT Validation)

## 🛠 Technologies Used
- Amazon Cognito
- AWS Lambda
- Amazon API Gateway
- IAM
- CloudShell / AWS CLI

## 📂 Project Structure
Show more lines
aws-cognito-api-secure-rest-api/ │ ├── lambda/ │ └── lambda_function.py │ ├── scripts/ │ └── deploy_commands.sh │ └── README.md

## ▶️ Usage
Run the deployment script:

```sh
bash scripts/deploy_commands.sh
📌 Author
Abhishek Tripathi
Project Engineer | Cloud & DevOps Enthusiast
