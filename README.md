## Event Driven Order Management System

An event-driven, serverless order management system built with AWS services (API Gateway, Lambda, DynamoDB, SQS, SNS and S3), provisioned with Terraform. Orders are placed through a REST API, queued in SQS for asynchronous processing and fanned out through SNS to notification and analytics queues. A Jenkins CI/CD pipeline automates testing, building and deployment.

Least Privilege IAM is implemented across the infrastructure to enforce security by ensuring that each service and resource has only the minimum permissions necessary to access specific resources and perform authorized actions.

## Architecture

![Architecture diagram](docs/architecture.png)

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

## Start up

Set REPO_URL in .env file

```bash
docker compose up

cd infra
terraform init -reconfigure -backend-config=envs/dev.backend.hcl
terraform plan -var-file=envs/dev.tfvars -var image_tag=<tag>

#access website
http://localhost:4566/order-system-website/orders.html
```

![Frontend display](docs/frontend_display.png)
