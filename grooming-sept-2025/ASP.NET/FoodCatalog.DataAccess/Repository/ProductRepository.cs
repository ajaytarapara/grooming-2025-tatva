using FoodCatalog.DataAccess.Interfaces;
using FoodCatalog.Model;

namespace FoodCatalog.DataAccess.Repository
{
    public class ProductRepository : Repository<Product>, IProductRepository
    {
        public ProductRepository(AppDbContext db) : base(db) { }
    }
}