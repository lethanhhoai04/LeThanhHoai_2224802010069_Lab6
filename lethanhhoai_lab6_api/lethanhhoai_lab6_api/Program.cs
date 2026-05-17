using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using System.Security.Cryptography;
using System.Text;
using lethanhhoai_lab6_api.Data;
using lethanhhoai_lab6_api.Models;
using lethanhhoai_lab6_api.Services;

var builder = WebApplication.CreateBuilder(args);

// Controllers + Swagger
builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

// EF Core — SQL Server
builder.Services.AddDbContext<ApplicationDbContext>(options =>
    options.UseSqlServer(
        builder.Configuration.GetConnectionString("DefaultConnection")));

// JWT Authentication
var jwtKey = builder.Configuration["Jwt:Key"]!;

builder.Services.AddAuthentication(options =>
{
    options.DefaultAuthenticateScheme = JwtBearerDefaults.AuthenticationScheme;
    options.DefaultChallengeScheme    = JwtBearerDefaults.AuthenticationScheme;
})
.AddJwtBearer(options =>
{
    options.RequireHttpsMetadata = false;
    options.SaveToken            = true;
    options.TokenValidationParameters = new TokenValidationParameters
    {
        ValidateIssuer           = true,
        ValidateAudience         = true,
        ValidateLifetime         = true,
        ValidateIssuerSigningKey = true,
        ValidIssuer              = builder.Configuration["Jwt:Issuer"],
        ValidAudience            = builder.Configuration["Jwt:Audience"],
        IssuerSigningKey         = new SymmetricSecurityKey(
                                       Encoding.UTF8.GetBytes(jwtKey))
    };
});

builder.Services.AddAuthorization();

// JWT Service
builder.Services.AddScoped<IJwtService, JwtService>();

// CORS
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowAll", policy =>
        policy.AllowAnyOrigin()
              .AllowAnyHeader()
              .AllowAnyMethod());
});

var app = builder.Build();

// Seed admin account on first run
await SeedAdminAsync(app);

app.UseSwagger();
app.UseSwaggerUI();

app.UseCors("AllowAll");

app.UseAuthentication();
app.UseAuthorization();

app.MapControllers();

app.Run();

// ── Seed admin ────────────────────────────────────────────────
static async Task SeedAdminAsync(WebApplication app)
{
    using var scope   = app.Services.CreateScope();
    var db            = scope.ServiceProvider.GetRequiredService<ApplicationDbContext>();

    // Đảm bảo DB đã tồn tại (không chạy migration, chỉ connect)
    await db.Database.CanConnectAsync();

    const string adminEmail    = "admin@gmail.com";
    const string adminPassword = "123456";

    var exists = await db.Users.AnyAsync(u => u.Email == adminEmail);
    if (!exists)
    {
        db.Users.Add(new User
        {
            FullName     = "Administrator",
            Email        = adminEmail,
            PasswordHash = HashPassword(adminPassword),
            Role         = "Admin"
        });
        await db.SaveChangesAsync();
    }
}

static string HashPassword(string password)
{
    byte[] salt = RandomNumberGenerator.GetBytes(16);
    byte[] hash = Rfc2898DeriveBytes.Pbkdf2(
        Encoding.UTF8.GetBytes(password),
        salt,
        iterations:    100_000,
        hashAlgorithm: HashAlgorithmName.SHA256,
        outputLength:  32);

    return $"{Convert.ToBase64String(salt)}:{Convert.ToBase64String(hash)}";
}
