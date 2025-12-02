using FoodCatalog.DataAccess.Interfaces;
using FoodCatalog.Model.Request;
using FoodCatalog.Utility.helper;
using FoodCatalogue.Business.Interfaces;
using static FoodCatalog.Utility.Exceptions;

namespace FoodCatalogue.Business.services
{
    public class AuthService : IAuthService
    {
        private readonly IUnitOfWork _unitOfWork;

        public AuthService(IUnitOfWork unitOfWork)
        {
            _unitOfWork = unitOfWork;
        }

        public async Task<(string token, string role, string username)> LoginAsync(LoginDto model)
        {
            // Replace this with actual DB check later
            if (model.Username == "admin" && model.Password == "password")
            {
                var token = JwtHelper.GenerateToken(model.Username, "Admin");
                return (token, "ADMIN", model.Username);
            }
            else if (model.Username == "user" && model.Password == "password")
            {
                var token = JwtHelper.GenerateToken(model.Username, "User");
                return (token, "USER", model.Username);
            }

            // Throw exception if user not found
            throw new NotFoundException("User not found or invalid credentials");
        }
    }
}