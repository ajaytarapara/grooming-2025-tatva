using FoodCatalog.Model.Request;
using FoodCatalog.Utility.helper;
using FoodCatalogue.Business.Interfaces;
using Microsoft.AspNetCore.Mvc;
using static FoodCatalog.Utility.Exceptions;

namespace FoodCatalogAPI.Controllers
{

    [ApiController]
    [Route("api/[controller]")]
    public class AuthController : BaseController
    {
        private readonly IAuthService _authService;
        private const string EntityName = "Category";

        public AuthController(IAuthService authService)
        {
            _authService = authService;
        }

        [HttpPost("login")]
        public async Task<IActionResult> Login([FromBody] LoginDto model)
        {
            var result = await _authService.LoginAsync(model);

            return SendResponse(new
            {
                token = result.token,
                role = result.role,
                username = result.username
            }, "Login successful");
        }
    }
}