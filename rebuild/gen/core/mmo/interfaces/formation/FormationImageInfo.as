// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formation
{
   public class FormationImageInfo
   {
      
      private var _formationId:int;
      
      private var _formationLevel:int;
      
      private var _positionStr:String;
      
      private var _petArr:Array;
      
      public function FormationImageInfo(param1:int, param2:int, param3:String, param4:Array, param5:*)
      {
         var _loc6_:Array = null;
         var _loc7_:* = undefined;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         super();
         this._formationId = param1;
         this._formationLevel = param2;
         this._positionStr = param3;
         if(Boolean(param5))
         {
            this._petArr = param4;
         }
         else
         {
            _loc6_ = [];
            for each(_loc7_ in param4)
            {
               _loc8_ = _loc7_["srpi"] == null ? -1 : int(_loc7_["srpi"]);
               _loc9_ = _loc7_["sepi"] == null ? -1 : int(_loc7_["sepi"]);
               _loc6_.push({
                  "id":_loc7_["id"],
                  "fr":_loc7_["fr"],
                  "n":_loc7_["n"],
                  "lv":_loc7_["lv"],
                  "srpi":_loc7_["srpi"],
                  "sepi":_loc7_["sepi"]
               });
            }
            this._petArr = _loc6_;
         }
      }
      
      public static function parseFormationInfo(param1:Object, param2:Boolean = false) : FormationImageInfo
      {
         return new FormationImageInfo(param1.cf.id,param1.cf.lv,param1.cf.ps,param1.cl,param2);
      }
      
      public function get formationId() : int
      {
         return this._formationId;
      }
      
      public function get formationLevel() : int
      {
         return this._formationLevel;
      }
      
      public function get positionStr() : String
      {
         return this._positionStr;
      }
      
      public function get petArr() : Array
      {
         return this._petArr;
      }
   }
}

