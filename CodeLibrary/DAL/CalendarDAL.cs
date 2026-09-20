using System.Data;
using GearGuruWeb.Models;

namespace GearGuruWeb.DAL
{
    /// <summary>Data access for scheduled maintenance calendar events.</summary>
    public class CalendarDAL
    {
        public DataTable GetByMonth(int year, int month)
        {
            return DbHelper.ExecuteTable("sp_Calendar_GetByMonth",
                DbHelper.Param("@Year", year), DbHelper.Param("@Month", month));
        }

        public void Insert(CalendarEvent ev)
        {
            DbHelper.ExecuteNonQuery("sp_Calendar_Insert",
                DbHelper.Param("@EventCode", ev.EventCode),
                DbHelper.Param("@Title", ev.Title),
                DbHelper.Param("@EventDate", ev.EventDate),
                DbHelper.Param("@RequestId", (object)ev.RequestId ?? System.DBNull.Value),
                DbHelper.Param("@AssignedToUserId", (object)ev.AssignedToUserId ?? System.DBNull.Value),
                DbHelper.Param("@Priority", ev.Priority),
                DbHelper.Param("@EventType", ev.EventType));
        }
    }
}
