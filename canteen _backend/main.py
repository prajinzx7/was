from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel

app = FastAPI(title="Campus Bites API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

MENU = [
    # Items
    {"id": "m1", "name": "Tea", "category": "Items", "price": 12.0, "stock": 40},
    {"id": "m2", "name": "Coffee", "category": "Items", "price": 15.0, "stock": 35},
    {"id": "m3", "name": "Unibic Chocolate Cookie", "category": "Items", "price": 10.0, "stock": 4},
    {"id": "m4", "name": "Vada", "category": "Items", "price": 10.0, "stock": 30},

    # A2B Packet
    {"id": "m5", "name": "Mini Thattai", "category": "A2B Packet", "price": 10.0, "stock": 20},
    {"id": "m6", "name": "Ompodi", "category": "A2B Packet", "price": 10.0, "stock": 3},
    {"id": "m7", "name": "Moong Dal", "category": "A2B Packet", "price": 10.0, "stock": 20},
    {"id": "m8", "name": "Alu Bhujia", "category": "A2B Packet", "price": 10.0, "stock": 20},
    {"id": "m9", "name": "Murukku", "category": "A2B Packet", "price": 10.0, "stock": 20},
    {"id": "m10", "name": "Mixture", "category": "A2B Packet", "price": 10.0, "stock": 20},

    # Ice Cream
    {"id": "m11", "name": "Mini Cone", "category": "Ice Cream", "price": 20.0, "stock": 15},
    {"id": "m12", "name": "Cup Ice Cream", "category": "Ice Cream", "price": 25.0, "stock": 15},
    {"id": "m13", "name": "Mini Kulfi", "category": "Ice Cream", "price": 15.0, "stock": 5},
    {"id": "m14", "name": "Pista Large Kulfi", "category": "Ice Cream", "price": 30.0, "stock": 10},
]

STAFF = [
    {
        "id": "s1",
        "name": "Prof. Karthik",
        "department": "CSE",
        "location": "Main Block - Room 204",
        "status": "Available",
    },
    {
        "id": "s2",
        "name": "Dr. Meena",
        "department": "ECE",
        "location": "Lab Complex - Floor 2",
        "status": "In Class",
    },
]

ORDERS: list[dict] = []
STUDENT_BALANCE = 250.0
ALLOWED_ORDER_STATUSES = {"placed", "preparing", "ready", "cancelled"}


class MenuItemIn(BaseModel):
    name: str
    category: str
    price: float
    stock: int


class StockAdjustIn(BaseModel):
    delta: int


class StaffStatusIn(BaseModel):
    name: str
    department: str
    location: str
    status: str


class OrderItemIn(BaseModel):
    id: str
    name: str
    qty: int
    price: float


class OrderIn(BaseModel):
    ordered_by: str
    roll_no: str | None = None
    role: str
    items: list[OrderItemIn]
    total: float


class OrderStatusIn(BaseModel):
    status: str


@app.get("/api/menu")
def get_menu():
    return MENU


@app.post("/api/menu")
def add_menu_item(payload: MenuItemIn):
    new_item = {
        "id": f"m{len(MENU) + 1}",
        "name": payload.name,
        "category": payload.category,
        "price": payload.price,
        "stock": payload.stock,
    }
    MENU.append(new_item)
    return new_item


@app.patch("/api/menu/{item_id}/stock")
def adjust_stock(item_id: str, payload: StockAdjustIn):
    for item in MENU:
        if item["id"] == item_id:
            item["stock"] = max(0, min(999, item["stock"] + payload.delta))
            return item
    raise HTTPException(status_code=404, detail="Menu item not found")


@app.get("/api/staff")
def get_staff():
    return STAFF


@app.post("/api/staff/status")
def update_staff_status(payload: StaffStatusIn):
    for staff in STAFF:
        if staff["name"].lower() == payload.name.lower():
            staff["department"] = payload.department
            staff["location"] = payload.location
            staff["status"] = payload.status
            return staff
    new_staff = {
        "id": f"s{len(STAFF) + 1}",
        "name": payload.name,
        "department": payload.department,
        "location": payload.location,
        "status": payload.status,
    }
    STAFF.insert(0, new_staff)
    return new_staff


@app.get("/api/orders")
def get_orders():
    return {"balance": STUDENT_BALANCE, "orders": ORDERS}


@app.post("/api/orders")
def create_order(payload: OrderIn):
    global STUDENT_BALANCE
    if not payload.items:
        raise HTTPException(status_code=400, detail="Order must contain at least one item")
    if payload.role == "Student" and STUDENT_BALANCE < payload.total:
        raise HTTPException(status_code=400, detail="Insufficient account balance")

    menu_by_id = {item["id"]: item for item in MENU}
    for line in payload.items:
        item = menu_by_id.get(line.id)
        if not item:
            raise HTTPException(status_code=404, detail=f"Menu item {line.id} not found")
        if item["stock"] < line.qty:
            raise HTTPException(status_code=400, detail=f"Insufficient stock for {item['name']}")

    for line in payload.items:
        menu_by_id[line.id]["stock"] = max(0, menu_by_id[line.id]["stock"] - line.qty)

    if payload.role == "Student":
        STUDENT_BALANCE -= payload.total

    order = {
        "id": f"CB-{101 + len(ORDERS)}",
        "ordered_by": payload.ordered_by,
        "roll_no": payload.roll_no,
        "role": payload.role,
        "items": [line.model_dump() for line in payload.items],
        "total": payload.total,
        "status": "placed",
    }
    ORDERS.insert(0, order)
    return {"balance": STUDENT_BALANCE, "order": order}


@app.patch("/api/orders/{order_id}/status")
def update_order_status(order_id: str, payload: OrderStatusIn):
    global STUDENT_BALANCE
    if payload.status not in ALLOWED_ORDER_STATUSES:
        raise HTTPException(status_code=400, detail="Invalid order status")

    for order in ORDERS:
        if order["id"] == order_id:
            prev_status = order["status"]
            order["status"] = payload.status
            if payload.status == "cancelled" and prev_status != "cancelled":
                if order["role"] == "Student":
                    STUDENT_BALANCE += order["total"]
                menu_by_id = {item["id"]: item for item in MENU}
                for line in order["items"]:
                    item = menu_by_id.get(line["id"])
                    if item:
                        item["stock"] += int(line["qty"])
            return {"balance": STUDENT_BALANCE, "order": order}
    raise HTTPException(status_code=404, detail="Order not found")