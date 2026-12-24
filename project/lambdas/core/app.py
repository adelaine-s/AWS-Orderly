import json, uuid, os, boto3
from decimal import Decimal

ENDPOINT = os.environ.get("FLOCI_ENDPOINT") or None

db = boto3.resource("dynamodb", endpoint_url=ENDPOINT, region_name=os.environ["REGION"])
sqs = boto3.client("sqs",endpoint_url=ENDPOINT, region_name=os.environ["REGION"])

QUEUE_URL=os.environ["ORDER_QUEUE_URL"]

PRODUCTS = db.Table("products")
CUSTOMERS = db.Table("customers")
ORDERS = db.Table("orders")

def reply(code, payload):
    return {
        "statusCode": code, 
        "headers":{"Content-Type":"application/json"},
        "body": json.dumps(payload, default=lambda o: int(o) if o % 1 == 0 else float(o))
    }

def lambda_handler(event, context):
    http = event.get("requestContext", {}).get("http", {})
    method = http.get("method") or event.get("httpMethod", "")
    path = (event.get("rawPath") or event.get("path") or "/").strip("/")
    stage = event.get("requestContext", {}).get("stage")

    if stage and stage != "$default" and (path == stage or path.startswith(stage + "/")):
        path = path[len(stage):].strip("/")

    body = json.loads(event.get("body") or "{}")
    parts = path.split("/") if path else []
    resource = parts[0] if parts else ""
    item_id = parts[1] if len(parts) > 1 else None

    if resource == "products":
        if method == "POST":
            item = {"product_id":str(uuid.uuid4()), "name":body["name"],
                    "price":Decimal(str(body["price"])), "stock":int(body["stock"]),
                    "category":body.get("category","General")}
            PRODUCTS.put_item(Item=item)
            return reply(201,item)
        
        if method == "GET" and item_id:
            result = PRODUCTS.get_item(Key={"product_id":item_id}).get("Item")
            return reply(200, result) if result else reply(404, {"error": "Product not found"})
        
        if method == "GET":
            return reply(200, PRODUCTS.scan().get("Items",[]))

    if resource == "customers":
        if method == "POST":
            item = {"customer_id":str(uuid.uuid4()), "name":body["name"],
                    "email":body["email"], "city":body.get("city","")}
            CUSTOMERS.put_item(Item=item)
            return reply(201, item)
        
        if method == "GET" and item_id:
            result = CUSTOMERS.get_item(Key={"customer_id":item_id}).get("Item")
            return reply(200,result) if result else reply(404, {"error":"Customer not found"})

    if resource == "orders":
        if method == "POST":
            customer_id = body.get("customer_id")
            requested = body.get("items", [])
            if not customer_id or not requested:
                return reply(400, {"error": "customer_id and items are required"})

            customer = CUSTOMERS.get_item(Key={"customer_id": customer_id}).get("Item")
            if not customer:
                return reply(404, {"error": "Customer not found"})

            total = Decimal("0")
            items = []
            for r in requested:
                pid = r.get("product_id")
                qty = r.get("quantity")
                if not pid or not isinstance(qty, int) or qty <= 0:
                    return reply(400, {"error": "Each item requires product_id and a positive integer quantity"})

                product = PRODUCTS.get_item(Key={"product_id": pid}).get("Item")
                if not product:
                    return reply(404, {"error": f"Product not found: {pid}"})
                if int(product["stock"]) < qty:
                    return reply(400, {"error": f"Insufficient stock for {pid}"})

                price = Decimal(str(product["price"]))  # DynamoDB rejects floats; keep money as Decimal
                total += price * qty
                items.append({
                    "product_id": pid,
                    "name": product["name"],
                    "quantity": qty,
                    "price": price,
                })

            order = {
                "order_id": str(uuid.uuid4()),
                "customer_id": customer_id,
                "items": items,
                "total_amount": total,
                "status": "PENDING",
            }
            ORDERS.put_item(Item=order)
            sqs.send_message(
                QueueUrl=QUEUE_URL, 
                MessageBody=json.dumps({"order_id":order["order_id"], "customer_id":customer_id}),
                MessageGroupId=customer_id,
            )
            return reply(201, {"message": "Order created", "order": order})

        if method == "GET" and item_id:
            order = ORDERS.get_item(Key={"order_id": item_id}).get("Item")
            return reply(200, order) if order else reply(404, {"error": "Order not found"})

    return reply(404, {"error":"Unsupported endpoint"})