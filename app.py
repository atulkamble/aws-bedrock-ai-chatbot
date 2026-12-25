# Copyright (c) 2026 Atul Kamble. Non-commercial educational use only.
# See LICENSE for permissions, restrictions and third-party rights.
"""Amazon Bedrock AI Assistant — Flask training application."""
import logging
import os
from flask import Flask, jsonify, render_template, request
import boto3
from botocore.config import Config
from botocore.exceptions import BotoCoreError, ClientError

app = Flask(__name__)
app.config["MAX_CONTENT_LENGTH"] = 128 * 1024
logging.basicConfig(level=logging.INFO)

REGION = os.getenv("AWS_REGION", "us-east-1")
MODEL_ID = os.getenv("BEDROCK_MODEL_ID", "amazon.nova-micro-v1:0")
MAX_OUTPUT_TOKENS = int(os.getenv("MAX_OUTPUT_TOKENS", "512"))

bedrock = boto3.client(
    "bedrock-runtime",
    region_name=REGION,
    config=Config(retries={"max_attempts": 5, "mode": "adaptive"}, connect_timeout=10, read_timeout=120),
)

@app.get("/")
def index():
    return render_template("index.html")

@app.get("/health")
def health():
    return jsonify(status="ok")

def normalize_messages(history):
    if not isinstance(history, list) or not 1 <= len(history) <= 11:
        raise ValueError("Provide between 1 and 11 messages.")
    normalized = []
    for index, message in enumerate(history):
        role = "user" if index % 2 == 0 else "assistant"
        if not isinstance(message, dict) or message.get("role") != role:
            raise ValueError("Messages must alternate between user and assistant.")
        value = message.get("text")
        if not isinstance(value, str) or not value.strip() or len(value) > 8000:
            raise ValueError("Each message needs 1–8000 characters.")
        normalized.append({"role": role, "content": [{"text": value.strip()}]})
    if normalized[-1]["role"] != "user":
        raise ValueError("Last message must be from the user.")
    return normalized

@app.post("/chat")
def chat():
    payload = request.get_json(silent=True)
    try:
        if not isinstance(payload, dict):
            raise ValueError("Expected a JSON object.")
        messages = normalize_messages(payload.get("messages"))
    except ValueError as exc:
        return jsonify(error=str(exc)), 400

    try:
        response = bedrock.converse(
            modelId=MODEL_ID,
            system=[{"text": "You are an accurate and helpful cloud computing tutor. Clearly state uncertainty."}],
            messages=messages,
            inferenceConfig={"maxTokens": MAX_OUTPUT_TOKENS, "temperature": 0.5},
        )
        answer = "".join(
            block.get("text", "")
            for block in response["output"]["message"].get("content", [])
        )
        return jsonify(
            response=answer,
            model=MODEL_ID,
            usage=response.get("usage", {}),
            stopReason=response.get("stopReason", ""),
        )
    except (ClientError, BotoCoreError):
        app.logger.exception("Bedrock API call failed")
        return jsonify(error="The AI service could not complete the request. Check server logs."), 502

@app.errorhandler(413)
def request_too_large(_error):
    return jsonify(error="Request too large."), 413

if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5000, debug=False)
