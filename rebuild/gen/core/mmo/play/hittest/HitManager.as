// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.hittest
{
   import flash.events.Event;
   import flash.utils.Dictionary;
   import mmo.loader.layer.LayerManager;
   import mmo.play.hittest.bumper.IBumper;
   
   public final class HitManager
   {
      
      private static const FRAME_INTERVAL:int = 16;
      
      private var _frameCnt:int;
      
      private var _bumperMap:Dictionary;
      
      private var _isChecking:Boolean;
      
      public function HitManager()
      {
         super();
         this._bumperMap = new Dictionary();
         this._isChecking = true;
         LayerManager.stage.addEventListener(Event.ENTER_FRAME,this.onEnterFrameHit);
      }
      
      public function addBumper(param1:IBumper) : *
      {
         this._bumperMap[param1.getName()] = param1;
      }
      
      public function removeBumper(param1:String) : void
      {
         delete this._bumperMap[param1];
      }
      
      public function stop() : void
      {
         this._isChecking = false;
      }
      
      public function continueAfterStop() : void
      {
         this._isChecking = true;
      }
      
      public function dispose() : void
      {
         var _loc1_:IBumper = null;
         this._isChecking = false;
         if(this._bumperMap != null)
         {
            for each(_loc1_ in this._bumperMap)
            {
               _loc1_.dispose();
            }
            this._bumperMap = null;
         }
      }
      
      private function onEnterFrameHit(param1:Event) : *
      {
         if(this._frameCnt-- >= 0)
         {
            return;
         }
         this._frameCnt = FRAME_INTERVAL;
         this.checkCollision();
      }
      
      private function checkCollision() : void
      {
         var _loc1_:IBumper = null;
         if(!this._isChecking)
         {
            return;
         }
         for each(_loc1_ in this._bumperMap)
         {
            _loc1_.checkCollision();
         }
      }
   }
}

