from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field
from typing import Optional, Literal
from uuid import uuid4
from datetime import datetime, timezone


app = FastAPI(
    title="DevOps Task Management API",
    description="Task Management Application",
    version="1.0.0"
)


# -------------------------
# Task Model
# -------------------------

class TaskCreate(BaseModel):
    title: str = Field(min_length=1, max_length=200)
    description: Optional[str] = None
    status: Literal["Pending", "In Progress", "Completed"] = "Pending"
    priority: Literal["Low", "Medium", "High"] = "Medium"


class Task(TaskCreate):
    id: str
    created_at: datetime


# Temporary database
tasks: dict[str, Task] = {}


# -------------------------
# Health Check
# -------------------------

@app.get("/health")
def health_check():
    return {
        "status": "healthy",
        "service": "task-management-api"
    }


# -------------------------
# Create Task
# -------------------------

@app.post("/tasks", response_model=Task, status_code=201)
def create_task(task: TaskCreate):

    task_id = str(uuid4())

    new_task = Task(
        id=task_id,
        created_at=datetime.now(timezone.utc),
        **task.model_dump()
    )

    tasks[task_id] = new_task

    return new_task


# -------------------------
# Get All Tasks
# -------------------------

@app.get("/tasks", response_model=list[Task])
def get_tasks():

    return list(tasks.values())


# -------------------------
# Task Statistics
# -------------------------

@app.get("/tasks/stats")
def task_statistics():

    total = len(tasks)

    completed = sum(
        1 for task in tasks.values()
        if task.status == "Completed"
    )

    pending = sum(
        1 for task in tasks.values()
        if task.status == "Pending"
    )

    in_progress = sum(
        1 for task in tasks.values()
        if task.status == "In Progress"
    )

    return {
        "total": total,
        "completed": completed,
        "pending": pending,
        "in_progress": in_progress
    }


# -------------------------
# Get Task By ID
# -------------------------

@app.get("/tasks/{task_id}", response_model=Task)
def get_task(task_id: str):

    if task_id not in tasks:
        raise HTTPException(
            status_code=404,
            detail="Task not found"
        )

    return tasks[task_id]


# -------------------------
# Update Task
# -------------------------

@app.put("/tasks/{task_id}", response_model=Task)
def update_task(task_id: str, task: TaskCreate):

    if task_id not in tasks:
        raise HTTPException(
            status_code=404,
            detail="Task not found"
        )

    existing_task = tasks[task_id]

    updated_task = Task(
        id=task_id,
        created_at=existing_task.created_at,
        **task.model_dump()
    )

    tasks[task_id] = updated_task

    return updated_task


# -------------------------
# Delete Task
# -------------------------

@app.delete("/tasks/{task_id}")
def delete_task(task_id: str):

    if task_id not in tasks:
        raise HTTPException(
            status_code=404,
            detail="Task not found"
        )

    del tasks[task_id]

    return {
        "message": "Task deleted successfully"
    }