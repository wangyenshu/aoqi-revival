// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.tip
{
   import mmo.common.object.ObjectCommon;
   
   public class AQTipEnum
   {
      
      private static var _isLock:Boolean = true;
      
      private var _frame:int;
      
      private var _params:Object;
      
      private var _confirmCallback:Function;
      
      private var _cancelCallback:Function;
      
      public function AQTipEnum(param1:int, param2:Object = null, param3:Function = null, param4:Function = null)
      {
         super();
         if(_isLock)
         {
            throw new Error("can not construct outter!");
         }
         this._frame = param1;
         this._params = param2;
         this._confirmCallback = param3;
         this._cancelCallback = param4;
      }
      
      public static function enum(param1:int, param2:Object = null, param3:Function = null, param4:Function = null) : AQTipEnum
      {
         _isLock = false;
         var _loc5_:AQTipEnum = new AQTipEnum(param1,param2,param3,param4);
         _isLock = true;
         return _loc5_;
      }
      
      public function get frame() : int
      {
         return this._frame;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
      
      public function get confirmCallback() : Function
      {
         return this._confirmCallback;
      }
      
      public function get cancelCallback() : Function
      {
         return this._cancelCallback;
      }
      
      public function set params(param1:Object) : void
      {
         this._params = param1;
         this._params = this.autoCheckFill(this._params);
      }
      
      public function goldParams(param1:int, param2:Object = null) : void
      {
         if(param2 == null)
         {
            param2 = {};
         }
         param2 = this.autoCheckFill(param2);
         this._params = ObjectCommon.combine({"gold":param1},param2);
      }
      
      public function diamondParams(param1:int, param2:Object = null) : void
      {
         if(param2 == null)
         {
            param2 = {};
         }
         param2 = this.autoCheckFill(param2);
         this._params = ObjectCommon.combine({"diamond":param1},param2);
      }
      
      private function autoCheckFill(param1:Object) : Object
      {
         if(param1 is Array)
         {
            return {"txt_":param1};
         }
         if(typeof param1 === "number" || typeof param1 === "string")
         {
            return {"txt_0":param1};
         }
         if(typeof param1 === "boolean")
         {
            return {"sv_0":param1};
         }
         return param1;
      }
      
      public function set confirmCallback(param1:Function) : void
      {
         this._confirmCallback = param1;
      }
      
      public function set cancelCallback(param1:Function) : void
      {
         this._cancelCallback = param1;
      }
      
      public function self(param1:Object, param2:Function = null, param3:Function = null) : AQTipEnum
      {
         this.params = param1;
         this.confirmCallback = param2;
         this.cancelCallback = param3;
         return this;
      }
      
      public function glodSelf(param1:int, param2:Object, param3:Function = null, param4:Function = null) : AQTipEnum
      {
         this.goldParams(param1,param2);
         this.confirmCallback = param3;
         this.cancelCallback = param4;
         return this;
      }
      
      public function diamondSelf(param1:int, param2:Object, param3:Function = null, param4:Function = null) : AQTipEnum
      {
         this.diamondParams(param1,param2);
         this.confirmCallback = param3;
         this.cancelCallback = param4;
         return this;
      }
   }
}

