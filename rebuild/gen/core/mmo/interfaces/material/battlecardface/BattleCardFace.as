// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.battlecardface
{
   import com.adobe.utils.StringUtil;
   import mmo.common.DateUtil;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   
   public class BattleCardFace extends Material
   {
      
      private var _linkObtain:String;
      
      private var _isOnline:Boolean;
      
      private var _isShow:Boolean;
      
      private var _display0:String;
      
      private var _display1:String;
      
      public function BattleCardFace(param1:int, param2:String, param3:String, param4:int, param5:String = "", param6:String = "", param7:String = "", param8:String = "")
      {
         super(param1,MaterialTypes.BATTLE_CARD_FACE,param2,0,0,false,1,false,1,param5,param8);
         this._linkObtain = param3;
         this._isOnline = !StringUtil.isNullOrEmpty(param3);
         this._isShow = param4 > 1 ? Boolean(DateUtil.isAfterTimeWithDelayClose(param4.toString())) : (param4 == 1 ? true : false);
         this._display0 = param6;
      }
      
      public function get linkObtain() : String
      {
         return this._linkObtain;
      }
      
      override public function get isOnline() : Boolean
      {
         return this._isOnline;
      }
      
      public function get isShow() : Boolean
      {
         return this._isShow;
      }
      
      public function get display0() : String
      {
         return this._display0;
      }
      
      public function get display1() : String
      {
         return this._display1;
      }
   }
}

