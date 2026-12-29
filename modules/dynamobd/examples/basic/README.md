# DynamoDB Table Example

This example demonstrates how to create a production-ready DynamoDB table with the following features:

- ✅ KMS encryption at rest
- ✅ Point-in-time recovery (PITR)
- ✅ DynamoDB Streams for change data capture (CDC)
- ✅ TTL (Time to Live) support
- ✅ Pay-per-request billing

## Understanding Hash Key vs Partition Key

**Hash Key = Partition Key** ✓

In DynamoDB terminology:
- **Partition Key** (AWS terminology): The primary key that determines which partition stores an item
- **Hash Key** (Terraform terminology): The same as partition key; called "hash key" because AWS uses a hash function to distribute data across partitions

**Key Points:**
- Every item in DynamoDB must have a partition key (hash key)
- The partition key uniquely identifies each item
- DynamoDB hashes the partition key value to determine which partition stores the item
- In this example: `word` is the partition key (hash key)

**Example Items:**
```json
{
  "word": "hello",           // ← Partition Key (Hash Key)
  "definition": "greeting",
  "expiration_time": 1735689600
}
```

## Setup & Deployment

### 1. Initialize Terraform

```bash
terraform init
```

### 2. Review the plan

```bash
terraform plan -var-file=example.tfvars
```

### 3. Apply the configuration

```bash
terraform apply -var-file=example.tfvars
```

Type `yes` to confirm. Deployment takes ~1-2 minutes.

### 4. Get the table info

```bash
terraform output
```

You'll see:
```
stream_arn = "arn:aws:dynamodb:us-east-1:123456789:table/dictionary-words/stream/2024-01-01T00:00:00.000"
table_arn = "arn:aws:dynamodb:us-east-1:123456789:table/dictionary-words"
table_name = "dictionary-words"
```

## Modifying the Configuration

### Change the Table Name

Edit `example.tfvars`:

```hcl
table_name = "my-custom-table"
```

Then apply:
```bash
terraform apply -var-file=example.tfvars
```

### Change the Hash Key (Partition Key)

Edit `example.tfvars`:

```hcl
hash_key = "user_id"
```

**Important:** This cannot be changed on an existing table. You must destroy and recreate:

```bash
terraform destroy -var-file=example.tfvars
terraform apply -var-file=example.tfvars
```

## Writing Items to the Table

### Using AWS CLI

```bash
# Put an item
aws dynamodb put-item \
  --table-name dictionary-words \
  --item '{"word":{"S":"hello"},"definition":{"S":"a greeting"},"expiration_time":{"N":"1735689600"}}'

# Get an item
aws dynamodb get-item \
  --table-name dictionary-words \
  --key '{"word":{"S":"hello"}}'

# Query items (by partition key)
aws dynamodb query \
  --table-name dictionary-words \
  --key-condition-expression "word = :word" \
  --expression-attribute-values '{":word":{"S":"hello"}}'
```

### Using Boto3 (Python)

```python
import boto3

dynamodb = boto3.resource('dynamodb', region_name='us-east-1')
table = dynamodb.Table('dictionary-words')

# Put an item
table.put_item(
    Item={
        'word': 'hello',
        'definition': 'a greeting',
        'expiration_time': 1735689600
    }
)

# Get an item
response = table.get_item(
    Key={'word': 'hello'}
)
print(response['Item'])

# Query items
response = table.query(
    KeyConditionExpression='word = :word',
    ExpressionAttributeValues={':word': 'hello'}
)
print(response['Items'])
```

## Table Features Explained

### 1. KMS Encryption

- Tables use the AWS-managed KMS key `alias/aws/dynamodb`.
- AWS KMS request charges apply.
- The module no longer accepts `enable_kms_encryption`, `kms_key_arn`, or
  `deletion_window_in_days`, and no longer exposes `kms_key_id` or `kms_key_arn`.
- Before upgrading a deployed module, preserve any previously created key and
  its policy outside this module; otherwise Terraform may remove the policy and
  schedule the key for deletion. Existing backups and other data may still
  require that key. Review the migration plan before applying.

### 2. Point-in-Time Recovery (PITR)

- Restore table to any point in the last 35 days
- Useful for accidental deletions
- Minimal performance impact

### 3. DynamoDB Streams

- Captures changes (insert, update, delete)
- Useful for:
  - Lambda triggers
  - Replication to other systems
  - Audit logs
  - Change data capture (CDC)

Enable with:
```bash
aws dynamodb get-stream-specification \
  --table-name dictionary-words
```

### 4. Time to Live (TTL)

- Automatically deletes items after expiration time
- Saves storage costs
- Items are deleted within 48 hours of expiration
- Example: `expiration_time: 1735689600` (Unix timestamp)

## Scaling & Costs

This example uses **Pay-Per-Request billing**:
- ✅ No capacity planning needed
- ✅ Scale automatically
- ✅ Pay per read/write unit used
- ✅ Good for variable/unpredictable workloads

**Cost Example (us-east-1):**
- Write: $1.25 per million write units
- Read: $0.25 per million read units
- Storage: $0.25 per GB per month

## Clean Up

```bash
terraform destroy -var-file=example.tfvars
```

## Module Outputs

The module provides these outputs:

| Output | Description |
|--------|-------------|
| `table_name` | DynamoDB table name |
| `table_arn` | Table ARN |
| `table_id` | Table ID (same as name) |
| `stream_arn` | DynamoDB stream ARN |
| `stream_label` | Stream timestamp |

## Next Steps

1. **Add a Sort Key**: For queries beyond just partition key
   - Modify module to support `sort_key` variable
   
2. **Add Global Secondary Indexes (GSI)**: Query by other attributes
   - Example: Index by `definition` to search definitions
   
3. **Enable DynamoDB Streams Consumer**: Process changes in real-time
   - Lambda triggers
   - Kinesis Data Streams
   
4. **Add Backup/Restore**: Automated backups beyond PITR
   - AWS Backup integration

## References

- [AWS DynamoDB Documentation](https://docs.aws.amazon.com/dynamodb/)
- [Terraform AWS DynamoDB Table](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/dynamodb_table)
- [DynamoDB Best Practices](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/best-practices.html)
