// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   
   public class ChangeNumberHelper
   {
      
      private var _res:Sprite;
      
      private var _nums:Array;
      
      private var _duration:int = 0;
      
      private var _tarNum:int;
      
      private var _curNum:int;
      
      private var _changeNum:int;
      
      private var _onUpdate:Function;
      
      public function ChangeNumberHelper(param1:Function)
      {
         super();
         this._res = new Sprite();
         this._onUpdate = param1;
         this._nums = this.getDObjList(this._res,"num");
      }
      
      private function onFrame(param1:Event) : void
      {
         if(this._duration > 0)
         {
            this._curNum += this._changeNum;
         }
         else
         {
            this._curNum = this._tarNum;
            this.deactivate();
         }
         this.updateNumber();
         --this._duration;
      }
      
      public function setNum(param1:int) : void
      {
         this._curNum = param1;
         this.updateNumber();
      }
      
      private function updateNumber() : void
      {
         this.applyFunc(this._onUpdate,null,[this._curNum]);
      }
      
      public function changeNum(param1:int, param2:int) : void
      {
         this._tarNum = param1;
         var _loc3_:int = Math.abs(this._tarNum - this._curNum);
         if(_loc3_ < param2)
         {
            this._changeNum = int(this._tarNum - this._curNum) / _loc3_;
            this._duration = _loc3_;
         }
         else
         {
            this._changeNum = int((this._tarNum - this._curNum) / param2);
            this._duration = param2;
         }
         this.activate();
      }
      
      private function activate() : void
      {
         this._res.removeEventListener(Event.ENTER_FRAME,this.onFrame);
         this._res.addEventListener(Event.ENTER_FRAME,this.onFrame);
      }
      
      private function deactivate() : void
      {
         this._res.removeEventListener(Event.ENTER_FRAME,this.onFrame);
      }
      
      private function getDObjList(param1:Sprite, param2:String, param3:Function = null) : Array
      {
         var _loc6_:DisplayObject = null;
         var _loc4_:Array = [];
         var _loc5_:int = 0;
         while(Boolean(_loc6_ = param1.getChildByName(param2 + _loc5_)))
         {
            _loc4_.push(_loc6_);
            this.applyFunc(param3,null,[_loc6_,_loc5_]);
            _loc5_++;
         }
         return _loc4_;
      }
      
      private function applyFunc(param1:Function, param2:* = null, param3:* = null) : void
      {
         if(param1 != null)
         {
            param1.apply(param2,param3);
         }
      }
      
      public function dispose() : void
      {
         this.deactivate();
      }
   }
}

