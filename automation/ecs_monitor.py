import sys
import boto3
from botocore.exceptions import BotoCoreError, ClientError

AWS_REGION = "ap-south-1"

ECS_CLUSTER = "devops-task-platform-dev-cluster"

ECS_SERVICES = [
    "devops-task-platform-dev-frontend-service",
    "devops-task-platform-dev-backend-service",
]


def check_ecs_services():
    ecs = boto3.client("ecs", region_name=AWS_REGION)

    response = ecs.describe_services(
        cluster=ECS_CLUSTER,
        services=ECS_SERVICES
    )

    overall_healthy = True

    print("\nAWS ECS SERVICE HEALTH REPORT")
    print("=" * 60)

    for failure in response.get("failures", []):
        print(f"Lookup failed: {failure}")
        overall_healthy = False

    found_services = set()

    for service in response.get("services", []):
        name = service["serviceName"]
        status = service["status"]

        desired = service["desiredCount"]
        running = service["runningCount"]
        pending = service["pendingCount"]

        found_services.add(name)

        healthy = (
            status == "ACTIVE"
            and desired > 0
            and running == desired
            and pending == 0
        )

        if not healthy:
            overall_healthy = False

        result = "HEALTHY" if healthy else "UNHEALTHY"

        print(f"\nService: {name}")
        print(f"Status: {status}")
        print(f"Desired tasks: {desired}")
        print(f"Running tasks: {running}")
        print(f"Pending tasks: {pending}")
        print(f"Result: {result}")

    missing_services = set(ECS_SERVICES) - found_services

    for name in sorted(missing_services):
        print(f"\nService missing: {name}")
        overall_healthy = False

    print("\n" + "=" * 60)

    if overall_healthy:
        print("OVERALL ECS STATUS: HEALTHY")
        return 0

    print("OVERALL ECS STATUS: UNHEALTHY")
    return 1


if __name__ == "__main__":
    try:
        sys.exit(check_ecs_services())

    except (BotoCoreError, ClientError) as error:
        print(f"AWS API error: {error}")
        sys.exit(2)