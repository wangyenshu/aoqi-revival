// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.fairy.buff
{
   public class FairyFriendBuff
   {
      
      public static const SHOW:String = "是";
      
      public static const NO_SHOW:String = "否";
      
      private var _buffId:int;
      
      private var _lastRound:int;
      
      private var _isFrontShow:Boolean;
      
      private var _showPos:String;
      
      private var _leftCornerType:int;
      
      private var _middleCornerType:int;
      
      private var _actEffect:String;
      
      private var _desc:String;
      
      private var _impCls:String;
      
      private var _extData:Object;
      
      public function FairyFriendBuff(param1:int, param2:int, param3:String, param4:String, param5:String, param6:String, param7:String, param8:String, param9:String, param10:Object = null)
      {
         super();
         this._buffId = param1;
         this._lastRound = param2;
         this._isFrontShow = param3 == SHOW ? true : false;
         this._showPos = param4;
         this._leftCornerType = FairyFriendBuffType.getBuffLeftCornerTypeByName(param5);
         this._middleCornerType = FairyFriendBuffType.getBuffMiddleCornerTypeByName(param6);
         this._actEffect = param7;
         this._desc = param8;
         this._impCls = param9;
         this._extData = param10;
      }
      
      public function get buffId() : int
      {
         return this._buffId;
      }
      
      public function get lastRound() : int
      {
         return this._lastRound;
      }
      
      public function get isFontShow() : Boolean
      {
         return this._isFrontShow;
      }
      
      public function get showPos() : String
      {
         return this._showPos;
      }
      
      public function get leftCornerType() : int
      {
         return this._leftCornerType;
      }
      
      public function get middleCornerType() : int
      {
         return this._middleCornerType;
      }
      
      public function get actEffect() : String
      {
         return this._actEffect;
      }
      
      public function get desc() : String
      {
         return this._desc;
      }
      
      public function get impClass() : String
      {
         return this._impCls;
      }
      
      public function get extData() : Object
      {
         return this._extData;
      }
   }
}

