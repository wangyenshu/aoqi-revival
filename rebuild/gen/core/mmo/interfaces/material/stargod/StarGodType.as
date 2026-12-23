// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.stargod
{
   public class StarGodType
   {
      
      public static const CAN_EQUIP:int = 1;
      
      public static const LIMIT_JOB_NO_ADD_ZDL:int = -1;
      
      public static const LIMIT_JOB_EXCLUSION:int = -2;
      
      private var _id:int;
      
      private var _name:String;
      
      private var _attackType:int;
      
      private var _limitJobExclusion:Array;
      
      public function StarGodType(param1:int, param2:String, param3:int, param4:Array)
      {
         super();
         this._id = param1;
         this._name = param2;
         this._attackType = param3;
         this._limitJobExclusion = param4;
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get attackType() : int
      {
         return this._attackType;
      }
      
      public function get limitJobNoAddZdl() : Array
      {
         return this.limitJobExclusion;
      }
      
      public function get limitJobExclusion() : Array
      {
         return this._limitJobExclusion;
      }
   }
}

