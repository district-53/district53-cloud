import os
import boto3

ec2 = boto3.client("ec2")


def handler(event, context):
    tag_key = os.environ["TAG_KEY"]
    tag_value = os.environ["TAG_VALUE"]
    name_prefix = os.environ.get("NAME_PREFIX", "").strip()

    filters = [
        {"Name": f"tag:{tag_key}", "Values": [tag_value]},
        {"Name": "instance-state-name", "Values": ["running"]},
    ]
    if name_prefix:
        filters.append({"Name": "tag:Name", "Values": [f"{name_prefix}*"]})

    resp = ec2.describe_instances(Filters=filters)

    instance_ids = [
        inst["InstanceId"]
        for res in resp.get("Reservations", [])
        for inst in res.get("Instances", [])
    ]

    if not instance_ids:
        print(f"No running instances found matching {tag_key}={tag_value}, prefix='{name_prefix}'")
        return {"stopped": []}

    print(f"Stopping instances: {instance_ids}")
    ec2.stop_instances(InstanceIds=instance_ids)
    return {"stopped": instance_ids}