using FoodCatalog.Model;
using Microsoft.EntityFrameworkCore;

namespace FoodCatalog.DataAccess;

public class AppDbContext : DbContext
{
    public AppDbContext(DbContextOptions<AppDbContext> options) : base(options) { }

    public DbSet<Category> Categories { get; set; }
    public DbSet<Product> Products { get; set; }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);
        modelBuilder.Entity<Category>().HasData(
            new Category { Id = 1, Name = "Fruits" },
            new Category { Id = 2, Name = "Vegetables" },
            new Category { Id = 3, Name = "Beverages" },
            new Category { Id = 4, Name = "Snacks" }
        );
    }

}

