Shell
# Environment Variables
export REGION="us-east-1"
export USER_POOL_NAME="MyAPIUserPool"
export API_NAME="SecureAPI"
export LAMBDA_FUNCTION_NAME="HelloWorldFunction"

# Create Cognito User Pool
USER_POOL_ID=$(aws cognito-idp create-user-pool \
--pool-name $USER_POOL_NAME \
--region $REGION \
--query 'UserPool.Id' \
--output text)

# Create User Pool Client
CLIENT_ID=$(aws cognito-idp create-user-pool-client \
--user-pool-id $USER_POOL_ID \
--client-name "APIClient" \
--explicit-auth-flows "ADMIN_NO_SRP_AUTH" "USER_PASSWORD_AUTH" \
--region $REGION \
--query 'UserPoolClient.ClientId' \
--output text)

# Create Test User
aws cognito-idp admin-create-user \
--user-pool-id $USER_POOL_ID \
--username "testuser" \
--temporary-password "TempPass123!" \
--message-action "SUPPRESS" \
--region $REGION

aws cognito-idp admin-set-user-password \
--user-pool-id $USER_POOL_ID \
--username "testuser" \
--password "MySecurePass123!" \
--permanent \
--region $REGION

# Create Lambda Function
zip function.zip lambda/lambda_function.py

LAMBDA_ROLE_ARN=$(aws iam create-role \
--role-name lambda-execution-role \
--assume-role-policy-document '{
"Version": "2012-10-17",
"Statement": [{
"Effect": "Allow",
"Principal": {"Service": "lambda.amazonaws.com"},
"Action": "sts:AssumeRole"
}]
}' --query 'Role.Arn' --output text)

aws iam attach-role-policy \
--role-name lambda-execution-role \
--.zip \
--region $REGION \
--query 'FunctionArn' --output text)

# Create API Gateway REST API
API_ID=$(aws apigateway create-rest-api \
--name $API_NAME \
--region $REGION \
--query 'id' --output text)

ROOT_RESOURCE_ID=$(aws apigateway get-resources \
--rest-api-id $API_ID \
--region $REGION \
--query 'items[0].id' --output text)

RESOURCE_ID=$(aws apigateway create-resource \
--rest-api-id $API_ID \
--parent-id $ROOT_RESOURCE_ID \
--path-part "hello" \
--region $REGION \
--query 'id' --output text)

# Cognito Authorizer
AUTHORIZER_ID=$(aws apigateway create-authorizer \
--rest-api-id $API_ID \
--name "CognitoAuthorizer" \
--type "COGNITO_USER_POOLS" \
--provider-arns "arn:aws:cognito-idp:$REGION:$(aws sts get-caller-identity --query Account --output text):userpool/$USER_POOL_ID" \
--identity-source "method.request.header.Authorization" \
--region $REGION \
--query 'id' --output text)

# Method + Integration
aws apigateway put-method \
--rest-api-id $API_ID \
--resource-id $RESOURCE_ID \
--http-method GET \
--authorization-type "COGNITO_USER_POOLS" \
--authorizer-id $AUTHORIZER_ID \
--region $REGION

aws apigateway put-integration \
--rest-api-id $API_ID \
--resource-id $RESOURCE_ID \
--http-method GET \
--type AWS_PROXY \
--integration-http-method POST \
--uri "arn:aws:apigateway:$REGION:lambda:path/2015-03-31/functions/$LAMBDA_ARN/invocations" \
--region $REGION

# Deploy API
aws apigateway create-deployment \
--rest-api-id $API_ID \
--stage-name "prod" \
--region $REGION
