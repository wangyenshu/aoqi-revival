// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formationpanel.fightpower
{
   public class FormationFightPowerEftInfo
   {
      
      private var _upUrl:String;
      
      private var _upCls:String;
      
      private var _downUrl:String;
      
      private var _downCls:String;
      
      public function FormationFightPowerEftInfo()
      {
         super();
      }
      
      public static function getDefault() : FormationFightPowerEftInfo
      {
         var _loc1_:FormationFightPowerEftInfo = new FormationFightPowerEftInfo();
         _loc1_.upUrl = "formationpanel/fightpowereft_res";
         _loc1_.upCls = "mmo.formationpanel.fightpower.Up_Res";
         _loc1_.downUrl = "formationpanel/fightpowereft_res";
         _loc1_.downCls = "mmo.formationpanel.fightpower.Down_Res";
         return _loc1_;
      }
      
      public function get upUrl() : String
      {
         return this._upUrl;
      }
      
      public function set upUrl(param1:String) : void
      {
         this._upUrl = param1;
      }
      
      public function get upCls() : String
      {
         return this._upCls;
      }
      
      public function set upCls(param1:String) : void
      {
         this._upCls = param1;
      }
      
      public function get downUrl() : String
      {
         return this._downUrl;
      }
      
      public function set downUrl(param1:String) : void
      {
         this._downUrl = param1;
      }
      
      public function get downCls() : String
      {
         return this._downCls;
      }
      
      public function set downCls(param1:String) : void
      {
         this._downCls = param1;
      }
   }
}

