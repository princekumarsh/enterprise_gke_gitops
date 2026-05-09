from fastapi import FastAPI
import time

app = FastAPI()

@app.get("/")
def root():
    return {"message": "Backend2 worker running"}

@app.get("/process")
def process():
    time.sleep(2)
    return {"status": "processed"}