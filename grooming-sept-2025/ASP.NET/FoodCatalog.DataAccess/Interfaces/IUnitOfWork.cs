namespace FoodCatalog.DataAccess.Interfaces
{
    public interface IUnitOfWork : IDisposable
    {
        Task SaveAsync();
        ICategoryRepository Category { get; }
        IProductRepository Product { get; }
    }
}