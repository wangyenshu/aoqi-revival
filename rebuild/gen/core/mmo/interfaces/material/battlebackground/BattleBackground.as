// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.battlebackground
{
   import com.adobe.utils.StringUtil;
   import mmo.common.DateUtil;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   
   public class BattleBackground extends Material
   {
      
      private var _linkObtain:String;
      
      private var _isOnline:Boolean;
      
      private var _isShow:Boolean;
      
      private var _petIds:String;
      
      private var _group:String;
      
      public function BattleBackground(param1:int, param2:String, param3:String, param4:String, param5:String, param6:int, param7:String = "", param8:String = "")
      {
         super(param1,MaterialTypes.BATTLE_BACKGROUND,param2,0,0,false,1,false,1,param7,param8);
         this._linkObtain = param3;
         this._isOnline = !StringUtil.isNullOrEmpty(param3);
         this._isShow = param6 > 1 ? Boolean(DateUtil.isAfterTimeWithDelayClose(param6.toString())) : (param6 == 1 ? true : false);
         this._petIds = param4;
         this._group = param5;
      }
      
      public function get linkObtain() : String
      {
         return this._linkObtain;
      }
      
      override public function get isOnline() : Boolean
      {
         return this._isOnline;
      }
      
      public function get petIds() : Array
      {
         if(!this._petIds)
         {
            return [];
         }
         return this._petIds.split("#").map(function(param1:*, param2:*, param3:*):*
         {
            return parseInt(param1);
         });
      }
      
      public function get groupIds() : Array
      {
         if(!this._group)
         {
            return [];
         }
         return this._group.split("#").map(function(param1:*, param2:*, param3:*):*
         {
            return parseInt(param1);
         });
      }
      
      public function get isShow() : Boolean
      {
         return this._isShow;
      }
   }
}

