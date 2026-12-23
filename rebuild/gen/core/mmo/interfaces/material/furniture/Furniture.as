// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.furniture
{
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   
   public class Furniture extends Material
   {
      
      private var _type:int;
      
      private var _mountPointType:int;
      
      private var _storageTableType:int;
      
      private var _des:String;
      
      private var _fixX:int = 0;
      
      private var _fixY:int = 0;
      
      private var _roomNum:int;
      
      public function Furniture(param1:int, param2:String, param3:int, param4:int, param5:int, param6:int, param7:Boolean, param8:int, param9:int, param10:Boolean, param11:int, param12:String, param13:int = 0, param14:int = 0, param15:int = 0)
      {
         super(param1,MaterialTypes.FURNITURE,param2,param9,param8,param10,param11,param7,param6,param12);
         this._type = param3;
         this._mountPointType = param4;
         this._storageTableType = param5;
         this._des = param12;
         this._fixX = param13;
         this._fixY = param14;
         this._roomNum = param15;
      }
      
      public function get roomNum() : int
      {
         return this._roomNum;
      }
      
      public function get type() : int
      {
         return this._type;
      }
      
      public function get mountPointType() : int
      {
         return this._mountPointType;
      }
      
      public function get storageTableType() : int
      {
         return this._storageTableType;
      }
      
      public function get fixX() : int
      {
         return this._fixX;
      }
      
      public function get fixY() : int
      {
         return this._fixY;
      }
   }
}

