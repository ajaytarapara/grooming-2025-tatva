using System.Net;
using System.Text.Json;
using FoodCatalog.Model.Response;
using static FoodCatalog.Utility.Exceptions;

namespace FoodCatalogAPI.Middleware
{
    public class ExceptionHandlingMiddleware
    {
        private readonly RequestDelegate _next;
        private readonly ILogger<ExceptionHandlingMiddleware> _logger;

        public ExceptionHandlingMiddleware(RequestDelegate next, ILogger<ExceptionHandlingMiddleware> logger)
        {
            _next = next;
            _logger = logger;
        }

        public async Task InvokeAsync(HttpContext context)
        {
            try
            {
                await _next(context);
                if (context.Response.StatusCode == (int)HttpStatusCode.Unauthorized)
                {
                    await HandleExceptionAsync(
                        context,
                        new UnauthorizedAccessException("Unauthorized access"),
                        HttpStatusCode.Unauthorized
                    );
                }
                else if (context.Response.StatusCode == (int)HttpStatusCode.Forbidden)
                {
                    await HandleExceptionAsync(
                        context,
                        new UnauthorizedAccessException("Forbidden"),
                        HttpStatusCode.Forbidden
                    );
                }
            }
            catch (NotFoundException ex)
            {
                await HandleExceptionAsync(context, ex, HttpStatusCode.NotFound);
            }
            catch (BadRequestException ex)
            {
                await HandleExceptionAsync(context, ex, HttpStatusCode.BadRequest);
            }
            catch (Exception ex)
            {
                await HandleExceptionAsync(context, ex, HttpStatusCode.InternalServerError, true);
            }
        }

        private static async Task HandleExceptionAsync(HttpContext context, Exception ex, HttpStatusCode statusCode, bool isUnexpected = false)
        {
            context.Response.StatusCode = (int)statusCode;
            context.Response.ContentType = "application/json";

            var response = new ApiResponse<string>(
                message: isUnexpected ? "An unexpected error occurred. Please try again later." : ex.Message,
                statusCode: context.Response.StatusCode,
                errors: new[] { ex.Message }
            );

            var json = JsonSerializer.Serialize(response);
            await context.Response.WriteAsync(json);
        }
    }
}