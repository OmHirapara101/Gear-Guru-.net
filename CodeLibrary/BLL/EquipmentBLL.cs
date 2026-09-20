using System;
using System.Collections.Generic;
using System.Data;
using GearGuruWeb.DAL;
using GearGuruWeb.Models;

namespace GearGuruWeb.BLL
{
    /// <summary>Business logic for equipment/asset CRUD, layered above EquipmentDAL.</summary>
    public class EquipmentBLL
    {
        private readonly EquipmentDAL _dal = new EquipmentDAL();

        public List<Equipment> GetAll(string search, string category, string status)
        {
            var table = _dal.GetAll(search, category, status);
            var list = new List<Equipment>();
            foreach (DataRow row in table.Rows) list.Add(EquipmentDAL.MapRow(row));
            return list;
        }

        public Equipment GetById(int equipmentId)
        {
            return _dal.GetById(equipmentId);
        }

        public int Create(Equipment eq)
        {
            Validate(eq);
            eq.EquipmentCode = _dal.GetNextCode();
            return _dal.Insert(eq);
        }

        public void Update(Equipment eq)
        {
            Validate(eq);
            _dal.Update(eq);
        }

        public void Delete(int equipmentId)
        {
            _dal.Delete(equipmentId);
        }

        public void MarkServiced(int equipmentId, DateTime serviceDate)
        {
            _dal.UpdateServiceDate(equipmentId, serviceDate);
        }

        private void Validate(Equipment eq)
        {
            if (string.IsNullOrWhiteSpace(eq.Name))
                throw new ArgumentException("Equipment name is required.");
            if (string.IsNullOrWhiteSpace(eq.Category))
                throw new ArgumentException("Category is required.");
            if (string.IsNullOrWhiteSpace(eq.Location))
                throw new ArgumentException("Location is required.");
            if (eq.WarrantyExpiry.HasValue && eq.PurchaseDate.HasValue && eq.WarrantyExpiry < eq.PurchaseDate)
                throw new ArgumentException("Warranty expiry cannot be before the purchase date.");
        }
    }
}
