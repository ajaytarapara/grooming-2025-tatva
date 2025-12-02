using FoodCatalog.Model.Response;
using Microsoft.AspNetCore.Mvc;

namespace FoodCatalogAPI.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class BaseController : ControllerBase
    {
        protected IActionResult SendResponse<T>(T data, string message = "Request successful", int statusCode = 200)
        {
            var response = new ApiResponse<T>(data, message, statusCode);
            return StatusCode(statusCode, response);
        }

        protected IActionResult SendError(string message = "Something went wrong", int statusCode = 400, IEnumerable<string>? errors = null)
        {
            var response = new ApiResponse<object>(message, statusCode, errors);
            return StatusCode(statusCode, response);
        }
    }
}