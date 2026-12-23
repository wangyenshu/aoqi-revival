// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.event
{
   import flash.display.Stage;
   import flash.events.Event;
   import mmo.loader.LoaderContainer;
   
   public class EnterFrameManager
   {
      
      private static var _instance:EnterFrameManager;
      
      private static var fid:uint = 0;
      
      private var frameListeners:Vector.<EnterFrameListener> = new Vector.<EnterFrameListener>();
      
      private var frameIndex:uint;
      
      private var isPause:Boolean;
      
      private var funcIndex:uint = 0;
      
      private var nextFrameListeners:Vector.<EnterFrameListener> = new Vector.<EnterFrameListener>();
      
      private var lowFrameListeners:Vector.<EnterFrameListener> = new Vector.<EnterFrameListener>();
      
      public function EnterFrameManager(param1:Stage = null)
      {
         super();
         if(Boolean(param1))
         {
            param1.addEventListener(Event.ENTER_FRAME,this.onFrame);
         }
         else
         {
            LoaderContainer.instance.stage.addEventListener(Event.ENTER_FRAME,this.onFrame);
         }
      }
      
      public static function get instance() : EnterFrameManager
      {
         if(_instance == null)
         {
            _instance = new EnterFrameManager();
         }
         return _instance;
      }
      
      public static function create() : EnterFrameManager
      {
         return new EnterFrameManager();
      }
      
      public static function get frameId() : uint
      {
         return fid;
      }
      
      public function registerFun(param1:Function, param2:Array = null, param3:int = 10) : Boolean
      {
         if(this.getFuncIndex(param1,this.frameListeners) >= 0)
         {
            return false;
         }
         this.frameListeners.push(new EnterFrameListener(param1,param2,param3,0));
         return true;
      }
      
      public function registerMulti(param1:Function, param2:Array = null, param3:int = 10) : uint
      {
         ++this.funcIndex;
         this.frameListeners.push(new EnterFrameListener(param1,param2,param3,this.funcIndex));
         return this.funcIndex;
      }
      
      public function registerNextFrame(param1:Function, param2:Array = null) : void
      {
         this.nextFrameListeners.push(new EnterFrameListener(param1,param2,1,0));
      }
      
      public function registerLowFrame(param1:Function, param2:Array = null) : void
      {
         this.lowFrameListeners.push(new EnterFrameListener(param1,param2,1,0));
      }
      
      public function removeFun(param1:Function) : Boolean
      {
         var _loc2_:int = this.getFuncIndex(param1,this.frameListeners);
         if(_loc2_ < 0)
         {
            return false;
         }
         this.frameListeners.splice(_loc2_,1);
         return true;
      }
      
      public function removeLowFrame(param1:Function) : Boolean
      {
         var _loc2_:int = this.getFuncIndex(param1,this.lowFrameListeners);
         if(_loc2_ < 0)
         {
            return false;
         }
         this.lowFrameListeners.splice(_loc2_,1);
         return true;
      }
      
      public function removeByKey(param1:uint) : Boolean
      {
         var _loc2_:int = this.getFuncIndexByKey(param1);
         if(_loc2_ < 0)
         {
            return false;
         }
         this.frameListeners.splice(_loc2_,1);
         return true;
      }
      
      public function isFuncReged(param1:Function) : Boolean
      {
         return this.getFuncIndex(param1,this.frameListeners) >= 0;
      }
      
      public function pause() : void
      {
         if(this == _instance)
         {
            return;
         }
         this.isPause = true;
      }
      
      public function play() : void
      {
         this.isPause = false;
      }
      
      public function dispose() : void
      {
         if(this == _instance)
         {
            return;
         }
         this.frameListeners = new Vector.<EnterFrameListener>();
         LoaderContainer.instance.stage.removeEventListener(Event.ENTER_FRAME,this.onFrame);
      }
      
      private function getFuncIndex(param1:Function, param2:Vector.<EnterFrameListener>) : int
      {
         var _loc3_:int = 0;
         while(_loc3_ < param2.length)
         {
            if(param1 == EnterFrameListener(param2[_loc3_]).func)
            {
               return _loc3_;
            }
            _loc3_++;
         }
         return -1;
      }
      
      private function getFuncIndexByKey(param1:uint) : int
      {
         var _loc2_:int = 0;
         while(_loc2_ < this.frameListeners.length)
         {
            if(param1 == EnterFrameListener(this.frameListeners[_loc2_]).key)
            {
               return _loc2_;
            }
            _loc2_++;
         }
         return -1;
      }
      
      private function onFrame(param1:Event) : void
      {
         var _loc7_:EnterFrameListener = null;
         if(this.isPause)
         {
            return;
         }
         ++this.frameIndex;
         if(_instance == this)
         {
            ++fid;
         }
         if(this.frameIndex >= 200000000)
         {
            this.frameIndex = 0;
         }
         var _loc2_:int = 0;
         var _loc3_:int = int(this.frameListeners.length);
         var _loc4_:int = this.frameListeners.length - 1;
         while(_loc4_ >= 0)
         {
            if(_loc4_ < this.frameListeners.length)
            {
               _loc7_ = this.frameListeners[_loc4_];
               if(this.frameIndex % _loc7_.frameRate == 0)
               {
                  _loc7_.func.apply(null,_loc7_.params);
                  _loc2_++;
               }
            }
            _loc4_--;
         }
         if(_loc2_ == _loc3_)
         {
            this.frameIndex = 0;
         }
         var _loc5_:Vector.<EnterFrameListener> = this.nextFrameListeners.concat();
         this.nextFrameListeners = new Vector.<EnterFrameListener>();
         this.applyListeners(_loc5_);
         var _loc6_:Vector.<EnterFrameListener> = this.lowFrameListeners.concat();
         this.applyListeners(_loc6_);
      }
      
      private function applyListeners(param1:Vector.<EnterFrameListener>) : void
      {
         var _loc2_:EnterFrameListener = null;
         for each(_loc2_ in param1)
         {
            _loc2_.func.apply(null,_loc2_.params);
         }
      }
   }
}

