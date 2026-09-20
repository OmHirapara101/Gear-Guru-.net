using System;
using System.Data;
using System.Data.SqlClient;
using GearGuruWeb.Models;

namespace GearGuruWeb.DAL
{
    /// <summary>Data access for the Equipment (asset) table.</summary>
    public class EquipmentDAL
    {
        public DataTable GetAll(string search, string category, string status)
        {
            return DbHelper.ExecuteTable("sp_Equipment_GetAll",
                DbHelper.Param("@Search", string.IsNullOrWhiteSpace(search) ? null : search),
                DbHelper.Param("@Category", category),
                DbHelper.Param("@Status", status));
        }

        public Equipment GetById(int equipmentId)
        {
            var table = DbHelper.ExecuteTable("sp_Equipment_GetById", DbHelper.Param("@EquipmentId", equipmentId));
            return table.Rows.Count == 0 ? null : MapRow(table.Rows[0]);
        }

        public string GetNextCode()
        {
            var outputParam = DbHelper.OutputParam("@NextCode", SqlDbType.NVarChar, 20);
            using (var conn = new SqlConnection(System.Configuration.ConfigurationManager
                       .ConnectionStrings["GearGuruConnection"].ConnectionString))
            using (var cmd = new SqlCommand("sp_Equipment_NextCode", conn) { CommandType = CommandType.StoredProcedure })
            {
                cmd.Parameters.Add(outputParam);
                conn.Open();
                cmd.ExecuteNonQuery();
                return outputParam.Value.ToString();
            }
        }

        public int Insert(Equipment eq)
        {
            var outputParam = DbHelper.OutputParam("@NewEquipmentId", SqlDbType.Int);
            using (var conn = new SqlConnection(System.Configuration.ConfigurationManager
                       .ConnectionStrings["GearGuruConnection"].ConnectionString))
            using (var cmd = new SqlCommand("sp_Equipment_Insert", conn) { CommandType = CommandType.StoredProcedure })
            {
                cmd.Parameters.Add(DbHelper.Param("@EquipmentCode", eq.EquipmentCode));
                cmd.Parameters.Add(DbHelper.Param("@Name", eq.Name));
                cmd.Parameters.Add(DbHelper.Param("@Category", eq.Category));
                cmd.Parameters.Add(DbHelper.Param("@Location", eq.Location));
                cmd.Parameters.Add(DbHelper.Param("@Status", eq.Status));
                cmd.Parameters.Add(DbHelper.Param("@SerialNumber", eq.SerialNumber));
                cmd.Parameters.Add(DbHelper.Param("@Manufacturer", eq.Manufacturer));
                cmd.Parameters.Add(DbHelper.Param("@Model", eq.Model));
                cmd.Parameters.Add(DbHelper.Param("@PurchaseDate", (object)eq.PurchaseDate ?? DBNull.Value));
                cmd.Parameters.Add(DbHelper.Param("@WarrantyExpiry", (object)eq.WarrantyExpiry ?? DBNull.Value));
                cmd.Parameters.Add(DbHelper.Param("@AssignedToUserId", (object)eq.AssignedToUserId ?? DBNull.Value));
                cmd.Parameters.Add(DbHelper.Param("@Notes", eq.Notes));
                cmd.Parameters.Add(outputParam);
                conn.Open();
                cmd.ExecuteNonQuery();
                return (int)outputParam.Value;
            }
        }

        public void Update(Equipment eq)
        {
            DbHelper.ExecuteNonQuery("sp_Equipment_Update",
                DbHelper.Param("@EquipmentId", eq.EquipmentId),
                DbHelper.Param("@Name", eq.Name),
                DbHelper.Param("@Category", eq.Category),
                DbHelper.Param("@Location", eq.Location),
                DbHelper.Param("@Status", eq.Status),
                DbHelper.Param("@SerialNumber", eq.SerialNumber),
                DbHelper.Param("@Manufacturer", eq.Manufacturer),
                DbHelper.Param("@Model", eq.Model),
                DbHelper.Param("@PurchaseDate", (object)eq.PurchaseDate ?? DBNull.Value),
                DbHelper.Param("@WarrantyExpiry", (object)eq.WarrantyExpiry ?? DBNull.Value),
                DbHelper.Param("@AssignedToUserId", (object)eq.AssignedToUserId ?? DBNull.Value),
                DbHelper.Param("@Notes", eq.Notes));
        }

        public void Delete(int equipmentId)
        {
            DbHelper.ExecuteNonQuery("sp_Equipment_Delete", DbHelper.Param("@EquipmentId", equipmentId));
        }

        public void UpdateServiceDate(int equipmentId, DateTime serviceDate)
        {
            DbHelper.ExecuteNonQuery("sp_Equipment_UpdateServiceDate",
                DbHelper.Param("@EquipmentId", equipmentId), DbHelper.Param("@LastServiceDate", serviceDate));
        }

        public static Equipment MapRow(DataRow row)
        {
            return new Equipment
            {
                EquipmentId = Convert.ToInt32(row["EquipmentId"]),
                EquipmentCode = row["EquipmentCode"].ToString(),
                Name = row["Name"].ToString(),
                Category = row["Category"].ToString(),
                Location = row["Location"].ToString(),
                Status = row["Status"].ToString(),
                SerialNumber = row["SerialNumber"] == DBNull.Value ? null : row["SerialNumber"].ToString(),
                Manufacturer = row["Manufacturer"] == DBNull.Value ? null : row["Manufacturer"].ToString(),
                Model = row["Model"] == DBNull.Value ? null : row["Model"].ToString(),
                PurchaseDate = row["PurchaseDate"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(row["PurchaseDate"]),
                WarrantyExpiry = row["WarrantyExpiry"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(row["WarrantyExpiry"]),
                LastServiceDate = row["LastServiceDate"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(row["LastServiceDate"]),
                AssignedToUserId = row["AssignedToUserId"] == DBNull.Value ? (int?)null : Convert.ToInt32(row["AssignedToUserId"]),
                AssignedToName = row["AssignedToName"] == DBNull.Value ? null : row["AssignedToName"].ToString(),
                Notes = row["Notes"] == DBNull.Value ? null : row["Notes"].ToString(),
                CreatedAt = Convert.ToDateTime(row["CreatedAt"])
            };
        }
    }
}
