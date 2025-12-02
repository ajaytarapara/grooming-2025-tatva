using FoodCatalog.DataAccess.Interfaces;
using FoodCatalog.Model;

namespace FoodCatalog.DataAccess.Repository
{
    public class UnitOfWork : IUnitOfWork
    {
        private readonly AppDbContext _db;

        // Backing fields for lazy initialization
        private ICategoryRepository _categoryRepository;

        private IProductRepository _productRepository;

        public UnitOfWork(AppDbContext db)
        {
            _db = db;
        }

        // Lazy-initialized property
        public ICategoryRepository Category =>
            _categoryRepository ??= new CategoryRepository(_db);

        public IProductRepository Product =>
         _productRepository ??= new ProductRepository(_db);

        public async Task SaveAsync()
        {
            await _db.SaveChangesAsync();
        }

        public void Dispose()
        {
            _db.Dispose();
        }
    }
}
