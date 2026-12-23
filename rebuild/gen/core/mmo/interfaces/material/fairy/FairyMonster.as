// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.fairy
{
   public class FairyMonster
   {
      
      private var _id:int;
      
      private var _name:String;
      
      private var _fairyId:int;
      
      private var _type:String;
      
      private var _atk:int;
      
      private var _hp:int;
      
      private var _def:int;
      
      private var _initCd:int;
      
      private var _normalCd:int;
      
      private var _gold:int;
      
      public function FairyMonster(param1:int, param2:String, param3:int, param4:String, param5:int, param6:int, param7:int, param8:int, param9:int, param10:int)
      {
         super();
         this._id = param1;
         this._name = param2;
         this._fairyId = param3;
         this._type = param4;
         this._atk = param5;
         this._def = param6;
         this._hp = param7;
         this._initCd = param8;
         this._normalCd = param9;
         this._gold = param10;
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get fairyId() : int
      {
         return this._fairyId;
      }
      
      public function get type() : int
      {
         return FairysType.getFairyTypeByTypeName(this._type);
      }
      
      public function get atk() : int
      {
         return this._atk;
      }
      
      public function get hp() : int
      {
         return this._hp;
      }
      
      public function get def() : int
      {
         return this._def;
      }
      
      public function get initCd() : int
      {
         return this._initCd;
      }
      
      public function get normalCd() : int
      {
         return this._normalCd;
      }
      
      public function get gold() : int
      {
         return this._gold;
      }
   }
}

