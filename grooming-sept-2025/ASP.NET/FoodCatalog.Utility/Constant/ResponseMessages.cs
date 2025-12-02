namespace FoodCatalog.Utility.Constant
{
    public class ResponseMessages
    {
        public static string RetrievedAll(string entity) => $"{entity}s retrieved successfully";
        public static string Retrieved(string entity) => $"{entity} retrieved successfully";
        public static string NotFound(string entity) => $"{entity} not found";
        public static string Created(string entity) => $"{entity} created successfully";
        public static string Updated(string entity) => $"{entity} updated successfully";
        public static string Deleted(string entity) => $"{entity} deleted successfully";
        public static string AlreadyExists(string entity) => $"{entity} already exists";
    }
}