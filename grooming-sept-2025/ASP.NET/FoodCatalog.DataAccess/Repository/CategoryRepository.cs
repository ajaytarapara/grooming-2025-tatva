using FoodCatalog.DataAccess.Interfaces;
using FoodCatalog.Model;

namespace FoodCatalog.DataAccess.Repository;

public class CategoryRepository : Repository<Category>, ICategoryRepository
{
    public CategoryRepository(AppDbContext db) : base(db) { }
}

