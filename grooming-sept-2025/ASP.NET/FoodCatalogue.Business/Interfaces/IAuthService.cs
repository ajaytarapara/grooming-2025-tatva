using FoodCatalog.Model.Request;

namespace FoodCatalogue.Business.Interfaces
{
    public interface IAuthService
    {
        Task<(string token, string role, string username)> LoginAsync(LoginDto model);
    }
}