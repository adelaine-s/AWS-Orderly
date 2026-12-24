import json, os, boto3 

ENDPOINT = os.environ.get("FLOCI_ENDPOINT") or None

db = boto3.resource("dynamodb", endpoint_url=ENDPOINT, region_name=os.environ["REGION"])
sns=boto3.client("sns", endpoint_url=ENDPOINT, region_name=os.environ["REGION"])

TOPIC_ARN= os.environ["SNS_TOPIC_ARN"]

ORDERS = db.Table("orders")

def lambda_handler(event, context):
    for record in event.get("Records", []):
        msg=json.loads(record["body"])
        order_id=msg["order_id"]
        order=ORDERS.get_item(Key={"order_id":order_id}).get("Item")

        if not order:
            raise ValueError(f"Missing order: {order_id}")
        
        if order.get("status")=="CONFIRMED": continue

        ORDERS.update_item(
            Key={"order_id":order_id},
            UpdateExpression="SET #s=:s",
            ExpressionAttributeNames={"#s":"status"},
            ExpressionAttributeValues={":s":"CONFIRMED"})

        event={
            "event":"ORDER_CONFIRMED",
            "order_id":order_id,
            "customer_id":order["customer_id"],
            "total_amount":order["total_amount"],
            "message":"Your order has been confirmed."
        }

        sns.publish(TopicArn=TOPIC_ARN,Subject="Order confirmation",Message=json.dumps(event))
        
        print("Confirmed order",order_id)
    return {"statusCode":200,"body":"Processed"}