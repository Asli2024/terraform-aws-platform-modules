import json
import os
from datetime import datetime

def handler(event, context):
    """
    Simple Lambda handler for API Gateway
    Returns a greeting message
    """
    
    environment = os.environ.get('ENVIRONMENT', 'unknown')
    timestamp = datetime.utcnow().isoformat()
    
    # Extract request path and method
    path = event.get('path', '/')
    method = event.get('httpMethod', 'GET')
    
    response = {
        'message': 'Hello from Lambda!',
        'environment': environment,
        'timestamp': timestamp,
        'path': path,
        'method': method,
        'request_id': event.get('requestContext', {}).get('requestId', 'unknown')
    }
    
    return {
        'statusCode': 200,
        'body': json.dumps(response),
        'headers': {
            'Content-Type': 'application/json'
        }
    }
