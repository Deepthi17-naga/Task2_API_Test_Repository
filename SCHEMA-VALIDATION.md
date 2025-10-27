# JSON Schema Validation Implementation

## 📋 **Overview**

Our Postman automation framework now includes comprehensive **JSON Schema Validation** for all API endpoints to ensure strict data structure compliance and catch any response format changes.

## 🎯 **Schema Validation Coverage**

### **1. POST /api/users - Create User**
```json
{
  "type": "object",
  "required": ["id", "name", "job", "createdAt"],
  "properties": {
    "id": {
      "type": "string",
      "pattern": "^[0-9]+$"
    },
    "name": {
      "type": "string",
      "minLength": 1,
      "maxLength": 100
    },
    "job": {
      "type": "string", 
      "minLength": 1,
      "maxLength": 100
    },
    "createdAt": {
      "type": "string",
      "format": "date-time"
    }
  },
  "additionalProperties": false
}
```

**Validates:**
- ✅ Required fields present (id, name, job, createdAt)
- ✅ Data types (string fields, numeric ID)
- ✅ Format constraints (ISO 8601 timestamp)
- ✅ Length limits (name/job 1-100 characters)
- ✅ No unexpected additional properties

### **2. GET /api/users/{id} - Retrieve User**
```json
{
  "type": "object",
  "required": ["data", "support"],
  "properties": {
    "data": {
      "type": "object",
      "required": ["id", "email", "first_name", "last_name", "avatar"],
      "properties": {
        "id": {
          "type": "number",
          "minimum": 1,
          "maximum": 12
        },
        "email": {
          "type": "string",
          "format": "email",
          "pattern": "^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$"
        },
        "first_name": {
          "type": "string",
          "minLength": 1,
          "maxLength": 50
        },
        "last_name": {
          "type": "string", 
          "minLength": 1,
          "maxLength": 50
        },
        "avatar": {
          "type": "string",
          "format": "uri",
          "pattern": "^https://"
        }
      },
      "additionalProperties": false
    },
    "support": {
      "type": "object",
      "required": ["url", "text"],
      "properties": {
        "url": {
          "type": "string",
          "format": "uri"
        },
        "text": {
          "type": "string",
          "minLength": 1
        }
      },
      "additionalProperties": false
    }
  },
  "additionalProperties": false
}
```

**Validates:**
- ✅ Nested object structure (data + support)
- ✅ User ID range (1-12 for Reqres.in)
- ✅ Email format validation
- ✅ HTTPS avatar URLs
- ✅ Support information structure
- ✅ No unexpected fields at any level

### **3. PUT /api/users/{id} - Update User**
```json
{
  "type": "object",
  "required": ["name", "job", "updatedAt"],
  "properties": {
    "name": {
      "type": "string",
      "minLength": 1,
      "maxLength": 100
    },
    "job": {
      "type": "string",
      "minLength": 1, 
      "maxLength": 100
    },
    "updatedAt": {
      "type": "string",
      "format": "date-time",
      "pattern": "^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}\\.\\d{3}Z$"
    }
  },
  "additionalProperties": false
}
```

**Validates:**
- ✅ Updated field presence and format
- ✅ ISO 8601 timestamp with milliseconds
- ✅ Data matches request payload
- ✅ No extra fields in response

### **4. DELETE /api/users/{id} - Delete User**
```json
{
  "type": "null",
  "description": "DELETE should return empty response body with 204 status"
}
```

**Validates:**
- ✅ Status code 204 No Content
- ✅ Empty response body
- ✅ Proper Content-Length headers
- ✅ No unexpected content

### **5. Error Responses (404 Not Found)**
```json
{
  "type": "object",
  "properties": {},
  "additionalProperties": false,
  "description": "404 responses should return empty object"
}
```

**Validates:**
- ✅ 404 status code
- ✅ Empty object response
- ✅ Proper error handling format

## 🔧 **Implementation Features**

### **Manual Schema Validation**
Since Postman doesn't have built-in JSON Schema validation, our implementation uses:

```javascript
// Manual schema validation approach
pm.expect(responseJson).to.be.an('object');
pm.expect(responseJson).to.have.all.keys('expected', 'keys');
pm.expect(responseJson.field).to.be.a('string').and.match(/pattern/);
```

### **Comprehensive Checks**
1. **Data Type Validation** - Ensures correct JavaScript types
2. **Format Validation** - Regex patterns for emails, URLs, timestamps
3. **Range Validation** - Min/max values and string lengths
4. **Structure Validation** - Required fields and no extra properties
5. **Business Logic Validation** - API-specific constraints

### **Detailed Logging**
```javascript
console.log('✅ POST Response Schema Validation: PASSED');
console.log('   Schema:', JSON.stringify(schema, null, 2));
```

## 📊 **Schema Validation Benefits**

### **Data Integrity Assurance**
- **Structural Consistency** - Ensures API responses maintain expected format
- **Type Safety** - Catches data type changes or corruption
- **Format Compliance** - Validates dates, emails, URLs follow standards
- **Boundary Testing** - Checks field length and value limits

### **Regression Detection**
- **API Changes** - Detects when API structure changes
- **Breaking Changes** - Identifies backwards compatibility issues
- **Data Quality** - Ensures response data meets quality standards
- **Contract Validation** - Verifies API adheres to documented contract

### **Enhanced Testing Coverage**
- **Positive Scenarios** - Valid data structure validation
- **Negative Scenarios** - Error response format validation
- **Edge Cases** - Boundary value and limit testing
- **Business Rules** - Domain-specific validation rules

## 🚀 **Running Schema Validation Tests**

### **Complete Test Suite with Schema Validation**
```cmd
.\run-tests.bat
```

### **Verbose Output to See Schema Details**
```cmd
newman run reqres-api-automation.postman_collection.json -e reqres-environment.postman_environment.json --verbose
```

### **Specific Schema Validation Testing**
```cmd
newman run reqres-api-automation.postman_collection.json -e reqres-environment.postman_environment.json --folder "User Management" --verbose
```

## 📋 **Expected Schema Validation Output**

```
✅ POST Response Schema Validation: PASSED
   Schema: {
     "type": "object",
     "required": ["id", "name", "job", "createdAt"],
     ...
   }

✅ GET Response Schema Validation: PASSED  
   User Data Schema Valid: 2 Janet Weaver

✅ PUT Response Schema Validation: PASSED
   Schema compliance verified for PUT response structure

✅ DELETE Response Schema Validation: PASSED
   Status: 204 No Content
   Body: Empty (as expected)

✅ 404 Error Response Schema Validation: PASSED
   Status: 404 Not Found
   Body: Empty object (as expected for non-existent resource)
```

## 🎯 **Schema Validation Test Categories**

| Test Category | Validation Focus | Example |
|---------------|------------------|---------|
| **Structure** | Required fields, object hierarchy | `pm.expect(obj).to.have.all.keys(...)` |
| **Types** | Data types (string, number, boolean) | `pm.expect(field).to.be.a('string')` |
| **Formats** | Patterns, formats (email, URL, date) | `pm.expect(email).to.match(/regex/)` |
| **Constraints** | Length, range, enum values | `pm.expect(str).to.have.length.greaterThan(0)` |
| **Business Rules** | Domain-specific validation | `pm.expect(id).to.be.within(1, 12)` |

## 💡 **Best Practices Implemented**

1. **Strict Validation** - `additionalProperties: false` prevents unexpected fields
2. **Comprehensive Coverage** - All endpoints and response types validated
3. **Clear Error Messages** - Detailed logging for failed validations
4. **Pattern Matching** - Regex validation for complex formats
5. **Range Checking** - Min/max constraints for numerical and string data
6. **Business Logic** - API-specific rules (user ID ranges, URL formats)

## 🔧 **Customization Guide**

### **Adding New Schema Validations**
```javascript
pm.test('Schema validation - Your Endpoint', function () {
    const schema = {
        type: 'object',
        required: ['field1', 'field2'],
        properties: {
            field1: { type: 'string' },
            field2: { type: 'number' }
        },
        additionalProperties: false
    };
    
    const responseJson = pm.response.json();
    // Add your validation logic here
});
```

### **Extending Existing Schemas**
- Modify schema objects in pre-request or test scripts
- Add new required fields or properties
- Update patterns for new formats
- Adjust constraints for business rule changes

## 📈 **Monitoring Schema Compliance**

The framework now provides comprehensive schema validation that will:
- **Alert** when API responses change structure
- **Prevent** regression bugs from response format changes  
- **Ensure** data quality and consistency
- **Document** expected API response formats
- **Validate** business rules and constraints

This makes the testing framework production-ready for detecting any API contract violations or unexpected changes!