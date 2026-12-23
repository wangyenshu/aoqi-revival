// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.battlebarrage
{
   import com.adobe.utils.StringUtil;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   
   public class BattleBarrage extends Material
   {
      
      private var _wordList:Array;
      
      private var _activity:String;
      
      private var _isOnline:Boolean;
      
      private var _hasCV:Boolean;
      
      public function BattleBarrage(param1:int, param2:String, param3:String, param4:String, param5:String, param6:int, param7:int, param8:String = "")
      {
         super(param1,MaterialTypes.BATTLE_BARRAGE,param2,0,0,false,1,false,1,param4,param8);
         this._wordList = param3.split("#");
         this._activity = param5;
         this._isOnline = !StringUtil.isNullOrEmpty(this._activity) && param6 == 1;
         this._hasCV = param7 == 1;
      }
      
      public function get wordList() : Array
      {
         return this._wordList.concat();
      }
      
      public function get length() : int
      {
         return this._wordList.length;
      }
      
      public function get activity() : String
      {
         return this._activity;
      }
      
      public function get hasCV() : Boolean
      {
         return this._hasCV;
      }
      
      override public function get isOnline() : Boolean
      {
         return this._isOnline;
      }
      
      public function getCVCls(param1:int) : String
      {
         return "mmo.battlebarrage.BarrageCV_" + id + "_" + param1;
      }
      
      public function getCVUrl() : String
      {
         return "battlebarrage/cv/barragerescv_" + id;
      }
   }
}

