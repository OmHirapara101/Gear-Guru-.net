using System.Data;

namespace GearGuruWeb.DAL
{
    /// <summary>Data access for the SystemSettings key/value store.</summary>
    public class SettingsDAL
    {
        public DataTable GetAll()
        {
            return DbHelper.ExecuteTable("sp_Settings_GetAll");
        }

        public void Upsert(string key, string value)
        {
            DbHelper.ExecuteNonQuery("sp_Settings_Upsert",
                DbHelper.Param("@SettingKey", key), DbHelper.Param("@SettingValue", value));
        }
    }
}
