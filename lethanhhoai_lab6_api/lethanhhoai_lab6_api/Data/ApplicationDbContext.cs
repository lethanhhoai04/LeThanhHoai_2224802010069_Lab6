using Microsoft.EntityFrameworkCore;
using lethanhhoai_lab6_api.Models;

namespace lethanhhoai_lab6_api.Data
{
    public class ApplicationDbContext : DbContext
    {
        public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options)
            : base(options) { }

        public DbSet<User> Users { get; set; }
    }
}
