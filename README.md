## Event Driven Order Management System

An event-driven, serverless order management system built with AWS services (API Gateway, Lambda, DynamoDB, SQS, SNS and S3), provisioned with Terraform. Orders are placed through a REST API, queued in SQS for asynchronous processing and fanned out through SNS to notification and analytics queues. A Jenkins CI/CD pipeline automates testing, building and deployment.

Least Privilege IAM is implemented across the infrastructure to enforce security by ensuring that each service and resource has only the minimum permissions necessary to access specific resources and perform authorized actions.

## Architecture

![Architecture diagram](docs/architecture.png)

## CI/CD pipeline

![pipeline](docs/jenkins_pipeline.png)

Stages run in this order:

- **Verify floci is running** (dev only): checks that Floci responds.
- **Terraform plan**: runs `terraform fmt -check`, `init`, and `validate`.
- **Install dependencies**: runs `uv sync` for the Python project.
- **Initialize ECR**: creates the ECR repository and gets its URL.
- **Build image**: builds the `core` and `order-processor` Lambda images.
- **Scan image**: scans both images with Trivy and fails on critical vulnerabilities.
- **Push image to ECR**: logs in to the registry and pushes both images.
- **Deploy infrastructure**: applies the Terraform resources and reads the API and website URLs.
- **Add seed data** (dev only): loads sample products and customers into DynamoDB.
- **API testing**: runs `pytest` against the deployed API.
- **Deploy frontend**: uploads the website to S3.

## Endpoints

| Method | Endpoint          | Description                                                                                                                                                                          |
| ------ | ----------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `GET`  | `/products`       | List all products                                                                                                                                                                    |
| `GET`  | `/products/{id}`  | Get a single product by ID                                                                                                                                                           |
| `POST` | `/products`       | Create a product (`name`, `price`, `stock`, optional `category`, which defaults to `General`)                                                                                        |
| `POST` | `/customers`      | Register a customer (`name`, `email`, optional `city`)                                                                                                                               |
| `GET`  | `/customers/{id}` | Get a single customer by ID                                                                                                                                                          |
| `POST` | `/orders`         | Place an order (`customer_id`, `items: [{product_id, quantity}]`). It checks the customer and stock, saves the order as `PENDING` and sends it to the SQS order queue for processing |
| `GET`  | `/orders/{id}`    | Get a single order by ID, including its status (`PENDING` or `CONFIRMED`)                                                                                                            |

## Setup

1. Start Jenkins:

```bash
docker compose up -d
```

2. Setup env variables

```bash
REPO_URL= #for dev env only
JENKINS_SECRET=
```

3. In the `environment` block of the `Jenkinsfile`, set:

- `TF_VAR_region`: the AWS region to deploy to.
- `TF_VAR_prefix`: the prefix added to every resource name.

4. Install the "AWS Credentials" plugin and create the agent node

5. Start jenkins agent

```bash
docker compose up -d agent
```

5. Add 2 AWS Credentials entries:

- `aws-floci`: for dev. Use the dummy values `aws-floci` and `aws-floci-secret`, since Floci doesn't check them.
- `aws-prod`: for prod only. Use your real AWS access key and secret.

## Frontend

![Frontend display](docs/frontend_display.png)

- `dev` deploys to Floci. After it finishes, the website is at
  `http://localhost:4566/<prefix>-order-system-website/orders.html`
- `prod` deploys to real AWS.
