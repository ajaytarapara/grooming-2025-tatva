namespace FoodCatalog.Model.Response
{
    public class ApiResponse<T>
    {
        public bool Success { get; set; }
        public string Message { get; set; }
        public T? Data { get; set; }
        public int StatusCode { get; set; }
        public IEnumerable<string>? Errors { get; set; }

        // Success constructor
        public ApiResponse(T? data, string message = "Request successful", int statusCode = 200)
        {
            Success = true;
            Data = data;
            Message = message;
            StatusCode = statusCode;
        }

        // Error constructor
        public ApiResponse(string message, int statusCode = 400, IEnumerable<string>? errors = null)
        {
            Success = false;
            Message = message;
            StatusCode = statusCode;
            Errors = errors;
        }
    }
}