import requests
import pandas as pd
from datetime import datetime
import time
import os
import re

# PATH CONFIGURATION 

BASE_PATH = "data"

# Create directory if it does not exist
os.makedirs(BASE_PATH, exist_ok=True)

RAW_CSV_PATH = f"{BASE_PATH}/raw_earthquakes.csv"
CLEANED_CSV_PATH = f"{BASE_PATH}/cleaned_earthquakes.csv"


# FETCH DATA FROM USGS API

url = "https://earthquake.usgs.gov/fdsnws/event/1/query"

all_records = []
start_year = 2020
end_year = 2026

for year in range(start_year, end_year + 1):
    for month in range(1, 13):
        start_date = f"{year}-{month:02d}-01"

        if month == 12:
            end_date = f"{year+1}-01-01"
        else:
            end_date = f"{year}-{month+1:02d}-01"

        params = {
            "format": "geojson",
            "starttime": start_date,
            "endtime": end_date,
            "minmagnitude": 3
        }

        response = requests.get(url, params=params)

        if response.status_code != 200:
            print("Request failed:", response.text[:200])
        else:
            data = response.json()
            if "features" in data:
                for feature in data["features"]:
                    prop = feature["properties"]
                    geom = feature["geometry"]

                    all_records.append({
                        "id": feature["id"],
                        "time": prop["time"],
                        "updated": prop["updated"],
                        "mag": prop["mag"],
                        "magType": prop["magType"],
                        "place": prop["place"],
                        "status": prop["status"],
                        "tsunami": prop["tsunami"],
                        "sig": prop["sig"],
                        "net": prop["net"],
                        "nst": prop.get("nst"),
                        "dmin": prop.get("dmin"),
                        "rms": prop.get("rms"),
                        "gap": prop.get("gap"),
                        "magError": prop.get("magError"),
                        "depthError": prop.get("depthError"),
                        "magNst": prop.get("magNst"),
                        "locationSource": prop.get("locationSource"),
                        "magSource": prop.get("magSource"),
                        "types": prop["types"],
                        "ids": prop["ids"],
                        "sources": prop["sources"],
                        "type": prop["type"],
                        "longitude": geom["coordinates"][0],
                        "latitude": geom["coordinates"][1],
                        "depth_km": geom["coordinates"][2]
                    })

# SAVE RAW DATA

df = pd.DataFrame(all_records)
df.to_csv(RAW_CSV_PATH, index=False)
print("Raw data saved successfully")


# LOAD RAW DATA FOR CLEANING

df = pd.read_csv(RAW_CSV_PATH)

df["time"] = pd.to_datetime(df["time"], unit="ms")
df["updated"] = pd.to_datetime(df["updated"], unit="ms")


# COUNTRY EXTRACTION

def extract_country(place):
    if pd.isna(place):
        return "Unknown"
    match = re.search(r",\s*(.*)$", place)
    return match.group(1) if match else "Unknown"

df["country"] = df["place"].apply(extract_country)


# NUMERIC CLEANING

numeric_cols = [
    "mag", "depth_km", "nst", "dmin", "rms",
    "gap", "magError", "depthError", "magNst", "sig"
]

for col in numeric_cols:
    df[col] = pd.to_numeric(df[col], errors="coerce").fillna(0)


# FEATURE ENGINEERING

df["year"] = df["time"].dt.year
df["month"] = df["time"].dt.month
df["day"] = df["time"].dt.day
df["day_of_week"] = df["time"].dt.day_name()

df["depth_category"] = df["depth_km"].apply(
    lambda x: "Shallow" if x < 50 else "Deep"
)

df["strength"] = df["mag"].apply(
    lambda x: "Strong" if x >= 7 else "Moderate"
)


# SAVE CLEANED DATA

df.to_csv(CLEANED_CSV_PATH, index=False)

print("Data cleaned and saved successfully")
print(f"Cleaned file location: {CLEANED_CSV_PATH}")
