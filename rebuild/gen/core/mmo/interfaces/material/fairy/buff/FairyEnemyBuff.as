// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.fairy.buff
{
   public class FairyEnemyBuff
   {
      
      private var _buffId:int;
      
      private var _name:String;
      
      private var _desc:String;
      
      private var _buffType:String;
      
      private var _extData:Object;
      
      public function FairyEnemyBuff(param1:int, param2:String, param3:String, param4:String, param5:Object = null)
      {
         super();
         this._buffId = param1;
         this._name = param2;
         this._desc = param3;
         this._buffType = param4;
         this._extData = param5;
      }
      
      public function get buffId() : int
      {
         return this._buffId;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get desc() : String
      {
         return this._desc;
      }
      
      public function get buffType() : String
      {
         return this._buffType;
      }
      
      public function get buffTypeId() : int
      {
         return FairyEnemyBuffType.getBuffTypeIdByName(this._buffType);
      }
      
      public function get extData() : Object
      {
         return this._extData;
      }
   }
}

