// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.battleloadingstyle
{
   import com.adobe.utils.StringUtil;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   
   public class BattleLoadingStyle extends Material
   {
      
      private var _linkObtain:String;
      
      private var _isOnline:Boolean;
      
      public function BattleLoadingStyle(param1:int, param2:String, param3:String, param4:int, param5:String = "", param6:String = "")
      {
         super(param1,MaterialTypes.BATTLE_LOADING_STYLE,param2,0,0,false,1,false,1,param5,param6);
         this._linkObtain = param3;
         this._isOnline = !StringUtil.isNullOrEmpty(param3) && param4 == 1;
      }
      
      public function get linkObtain() : String
      {
         return this._linkObtain;
      }
      
      override public function get isOnline() : Boolean
      {
         return this._isOnline;
      }
   }
}

