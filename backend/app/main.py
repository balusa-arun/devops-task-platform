from datetime import datetime, timezone
from typing import Literal, Optional
from uuid import uuid4
#from fastapi.routing import APIRoute
import logging

from botocore.exceptions import ClientError, BotoCoreError
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field

from app.database import table


logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = FastAPI(
    title="DevOps Task Management API",
    description="FastAPI with Amazon DynamoDB",
    version="2.0.0"
)


class TaskCreate(BaseModel):
    title: str = Field(min_length=1, max_length=200)
    description: Optional[str] = None
    status: Literal[
        "Pending", "In Progress", "Completed"
    ] = "Pending"
    priority: Literal[
        "Low", "Medium", "High"
    ] = "Medium"


class Task(TaskCreate):
    id: str
    created_at: datetime


def database_error(error):
    logger.error("DynamoDB operation failed: %s", error)
    raise HTTPException(
        status_code=503,
        detail="Database operation failed"
    )


@app.get("/api/health")
def health_check():
    return {
        "status": "healthy",
        "service": "task-management-api"
    }


@app.post("/api/tasks", response_model=Task, status_code=201)
def create_task(task: TaskCreate):

    task_data = {
        **task.model_dump(),
        "id": str(uuid4()),
        "created_at": datetime.now(
            timezone.utc
        ).isoformat()
    }

    try:
        table.put_item(
            Item=task_data,
            ConditionExpression="attribute_not_exists(id)"
        )

    except (ClientError, BotoCoreError) as error:
        database_error(error)

    return task_data


@app.get("/api/tasks", response_model=list[Task])
def get_tasks():

    try:
        items = []

        response = table.scan(
            ConsistentRead=True
        )

        items.extend(response.get("Items", []))

        while "LastEvaluatedKey" in response:
            response = table.scan(
                ExclusiveStartKey=response["LastEvaluatedKey"],
                ConsistentRead=True
            )

            items.extend(response.get("Items", []))

        return items

    except (ClientError, BotoCoreError) as error:
        database_error(error)


@app.get("/api/tasks/stats")
def task_statistics():

    tasks = get_tasks()

    return {
        "total": len(tasks),

        "completed": sum(
            task.get("status") == "Completed"
            for task in tasks
        ),

        "pending": sum(
            task.get("status") == "Pending"
            for task in tasks
        ),

        "in_progress": sum(
            task.get("status") == "In Progress"
            for task in tasks
        )
    }


@app.get("/api/tasks/{task_id}", response_model=Task)
def get_task(task_id: str):

    try:
        response = table.get_item(
            Key={"id": task_id},
            ConsistentRead=True
        )

    except (ClientError, BotoCoreError) as error:
        database_error(error)

    item = response.get("Item")

    if not item:
        raise HTTPException(
            status_code=404,
            detail="Task not found"
        )

    return item


@app.put("/api/tasks/{task_id}", response_model=Task)
def update_task(task_id: str, task: TaskCreate):

    try:
        response = table.update_item(
            Key={"id": task_id},

            UpdateExpression=(
                "SET title = :title, "
                "description = :description, "
                "#task_status = :status, "
                "priority = :priority"
            ),

            ConditionExpression="attribute_exists(id)",

            ExpressionAttributeNames={
                "#task_status": "status"
            },

            ExpressionAttributeValues={
                ":title": task.title,
                ":description": task.description,
                ":status": task.status,
                ":priority": task.priority
            },

            ReturnValues="ALL_NEW"
        )

    except ClientError as error:
        if error.response["Error"]["Code"] == \
                "ConditionalCheckFailedException":
            raise HTTPException(
                status_code=404,
                detail="Task not found"
            )

        database_error(error)

    except BotoCoreError as error:
        database_error(error)

    return response["Attributes"]


@app.delete("/api/tasks/{task_id}")
def delete_task(task_id: str):

    try:
        table.delete_item(
            Key={"id": task_id},
            ConditionExpression="attribute_exists(id)"
        )

    except ClientError as error:
        if error.response["Error"]["Code"] == \
                "ConditionalCheckFailedException":
            raise HTTPException(
                status_code=404,
                detail="Task not found"
            )

        database_error(error)

    except BotoCoreError as error:
        database_error(error)

    return {
        "message": "Task deleted successfully"
    }