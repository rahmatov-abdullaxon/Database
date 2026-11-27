use carpet_cleaning_db;
/* switched to db carpet_cleaning_db */

db.customers.drop();
/* true */

db.service_jobs.drop();
/* true */

db.createCollection("customers", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["_id", "name", "email", "is_residential", "is_commercial", "phone_numbers"],
      properties: {
        _id: { bsonType: "int" },
        name: { bsonType: "string" },
        email: { bsonType: "string" },
        is_residential: { bsonType: "bool" },
        is_commercial: { bsonType: "bool" },
        preferred_time: { bsonType: "string" },
        business_name: { bsonType: "string" },
        phone_numbers: {
          bsonType: "array",
          minItems: 1,
          maxItems: 3,
          uniqueItems: true,
          items: { bsonType: "string" }
        }
      },
      allOf: [
        {
          anyOf: [
            { properties: { is_residential: { enum: [true] } } },
            { properties: { is_commercial: { enum: [true] } } }
          ]
        },
        {
          anyOf: [
            { properties: { is_residential: { enum: [false] } } },
            { required: ["preferred_time"] }
          ]
        },
        {
          anyOf: [
            { properties: { is_commercial: { enum: [false] } } },
            { required: ["business_name"] }
          ]
        }
      ]
    }
  }
});
/* { ok: 1 } */

db.customers.createIndex({ email: 1 }, { unique: true });
/* email_1 */

db.createCollection("service_jobs", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["_id", "customer_id", "property_id", "booking_date", "status", "labour", "materials", "discount", "total", "visits"],
      properties: {
        _id: { bsonType: "int" },
        customer_id: { bsonType: "int" },
        property_id: { bsonType: "int" },
        booking_date: { bsonType: "date" },
        status: { enum: ["Booked", "Underway", "Completed"] },
        labour: { bsonType: ["double", "decimal", "int"], minimum: 0 },
        materials: { bsonType: ["double", "decimal", "int"], minimum: 0 },
        discount: { bsonType: ["double", "decimal", "int"], minimum: 0 },
        total: { bsonType: ["double", "decimal", "int"], minimum: 0 },
        visits: {
          bsonType: "array",
          items: {
            bsonType: "object",
            required: ["visit_number", "start_time", "finish_time"],
            properties: {
              visit_number: { bsonType: "int", minimum: 1 },
              start_time: { bsonType: "date" },
              finish_time: { bsonType: "date" }
            }
          }
        }
      }
    }
  }
});
/* { ok: 1 } */

db.customers.insertOne({
  _id: NumberInt(1),
  name: "Aziza Rakhimova",
  email: "aziza.r@example.uz",
  is_residential: true,
  is_commercial: false,
  preferred_time: "10:00:00",
  phone_numbers: ["+998901234567", "+998712345678"]
});
/*
{
  acknowledged: true,
  insertedId: Int32(1)
}
*/

db.customers.insertMany([
  {
    _id: NumberInt(2),
    name: "Timur Alimov",
    email: "t.alimov@silkroadhotel.uz",
    is_residential: false,
    is_commercial: true,
    business_name: "Silk Road Boutique Hotel",
    phone_numbers: ["+998935554433"]
  },
  {
    _id: NumberInt(3),
    name: "Dilshod Karimov",
    email: "dilshod@karimovstudio.uz",
    is_residential: true,
    is_commercial: true,
    preferred_time: "18:30:00",
    business_name: "Karimov Design Studio",
    phone_numbers: ["+998909876543", "+998971112233", "+998712009988"]
  },
  {
    _id: NumberInt(4),
    name: "Temporary Test Client",
    email: "temp@example.uz",
    is_residential: true,
    is_commercial: false,
    preferred_time: "14:00:00",
    phone_numbers: ["+998900001122"]
  }
]);
/*
{
  acknowledged: true,
  insertedIds: {
    '0': Int32(2),
    '1': Int32(3),
    '2': Int32(4)
  }
}
*/

db.service_jobs.insertMany([
  {
    _id: NumberInt(101),
    customer_id: NumberInt(1),
    property_id: NumberInt(10),
    booking_date: new Date("2026-11-25"),
    status: "Completed",
    labour: 120.00,
    materials: 30.00,
    discount: 10.00,
    total: 140.00,
    visits: [
      {
        visit_number: NumberInt(1),
        start_time: new Date("2026-11-26T10:00:00Z"),
        finish_time: new Date("2026-11-26T12:30:00Z")
      }
    ]
  },
  {
    _id: NumberInt(102),
    customer_id: NumberInt(2),
    property_id: NumberInt(22),
    booking_date: new Date("2026-11-26"),
    status: "Underway",
    labour: 450.00,
    materials: 110.00,
    discount: 50.00,
    total: 510.00,
    visits: [
      {
        visit_number: NumberInt(1),
        start_time: new Date("2026-11-27T09:00:00Z"),
        finish_time: new Date("2026-11-27T13:00:00Z")
      },
      {
        visit_number: NumberInt(2),
        start_time: new Date("2026-11-28T09:00:00Z"),
        finish_time: new Date("2026-11-28T12:00:00Z")
      }
    ]
  }
]);
/*
{
  acknowledged: true,
  insertedIds: {
    '0': Int32(101),
    '1': Int32(102)
  }
}
*/

db.customers.find({ is_residential: true, is_commercial: true });
/*
[
  {
    _id: 3,
    name: 'Dilshod Karimov',
    email: 'dilshod@karimovstudio.uz',
    is_residential: true,
    is_commercial: true,
    preferred_time: '18:30:00',
    business_name: 'Karimov Design Studio',
    phone_numbers: [
      '+998909876543',
      '+998971112233',
      '+998712009988'
    ]
  }
]
*/

db.service_jobs.find({ total: { $gte: 200 } });
/*
[
  {
    _id: 102,
    customer_id: 2,
    property_id: 22,
    booking_date: ISODate('2026-11-26T00:00:00.000Z'),
    status: 'Underway',
    labour: 450,
    materials: 110,
    discount: 50,
    total: 510,
    visits: [
      {
        visit_number: 1,
        start_time: ISODate('2026-11-27T09:00:00.000Z'),
        finish_time: ISODate('2026-11-27T13:00:00.000Z')
      },
      {
        visit_number: 2,
        start_time: ISODate('2026-11-28T09:00:00.000Z'),
        finish_time: ISODate('2026-11-28T12:00:00.000Z')
      }
    ]
  }
]
*/

db.service_jobs.find({
  visits: { $elemMatch: { visit_number: 2 } }
});
/*
[
  {
    _id: 102,
    customer_id: 2,
    property_id: 22,
    booking_date: ISODate('2026-11-26T00:00:00.000Z'),
    status: 'Underway',
    labour: 450,
    materials: 110,
    discount: 50,
    total: 510,
    visits: [
      {
        visit_number: 1,
        start_time: ISODate('2026-11-27T09:00:00.000Z'),
        finish_time: ISODate('2026-11-27T13:00:00.000Z')
      },
      {
        visit_number: 2,
        start_time: ISODate('2026-11-28T09:00:00.000Z'),
        finish_time: ISODate('2026-11-28T12:00:00.000Z')
      }
    ]
  }
]
*/

db.service_jobs.updateOne(
  { _id: 102 },
  { $set: { status: "Completed" } }
);
/*
{
  acknowledged: true,
  insertedId: null,
  matchedCount: 1,
  modifiedCount: 1,
  upsertedCount: 0
}
*/

db.service_jobs.updateOne(
  { _id: 102 },
  { $inc: { labour: 50.00, total: 50.00 } }
);
/*
{
  acknowledged: true,
  insertedId: null,
  matchedCount: 1,
  modifiedCount: 1,
  upsertedCount: 0
}
*/

db.customers.deleteOne({ _id: 4 });
/*
{
  acknowledged: true,
  deletedCount: 1
}
*/

db.service_jobs.aggregate([
  {
    $match: {
      status: "Completed",
      booking_date: { $gte: ISODate("2026-11-01") }
    }
  },
  {
    $unwind: "$visits"
  },
  {
    $group: {
      _id: "$customer_id",
      completed_visits: { $sum: 1 },
      total_visit_value: { $sum: "$total" }
    }
  },
  {
    $sort: { total_visit_value: -1 }
  },
  {
    $limit: 5
  }
]);
/*
[
  {
    _id: 2,
    completed_visits: 2,
    total_visit_value: 1120
  },
  {
    _id: 1,
    completed_visits: 1,
    total_visit_value: 140
  }
]
*/

/*
  SELECT
      sj.customer_id,
      COUNT(*)      AS completed_visits,
      SUM(sj.total) AS total_visit_value
  FROM service_job sj
  JOIN service_visit sv
      ON sv.job_id = sj.job_id
  WHERE sj.status = 'Completed'
    AND sj.booking_date >= DATE '2026-11-01'
  GROUP BY sj.customer_id
  ORDER BY total_visit_value DESC
  LIMIT 5;
*/
