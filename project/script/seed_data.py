import boto3, os

db = boto3.resource(
    "dynamodb", 
    endpoint_url= os.environ.get("FLOCI_ENDPOINT") or None,
)

products = db.Table("products")
customers = db.Table("customers")

products_list = [
    {"product_id":"P1001","name":"Laptop","price":1200,"stock":10,"category":"Electronics"},
    {"product_id":"P1002","name":"Mouse","price":25,"stock":50,"category":"Accessories"},
    {"product_id":"P1003","name":"Keyboard","price":75,"stock":30,"category":"Accessories"},
]

customers_list = [
    {"customer_id":"C1001","name":"John Smith","email":"john@example.com","city":"Toronto"},
    {"customer_id":"C1002","name":"Sarah Lee","email":"sarah@example.com","city":"Brantford"},
]

for item in products_list:
    products.put_item(Item=item)

for item in customers_list:
    customers.put_item(Item=item)