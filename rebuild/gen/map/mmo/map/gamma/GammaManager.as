// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
// REVIVAL: patched (tools/data/module-patches.json): the 2014 ConfigReader has no isTesting (not a test server).
package mmo.map.gamma
{
   import flash.events.KeyboardEvent;
   import flash.ui.Keyboard;
   import mmo.common.DateUtil;
   import mmo.config.ConfigReader;
   import mmo.loader.layer.LayerManager;
   import mmo.map.gamma.view.GammaMainPanel;
   
   public class GammaManager
   {
      
      private static var _inst:GammaManager;
      
      private static const OPEN_SEQ:Array = [Keyboard.A,Keyboard.A,Keyboard.C,Keyboard.C];
      
      private var _lastUpTime:Number = 0;
      
      private var _inputSeq:Array = [];
      
      public function GammaManager()
      {
         super();
      }
      
      public static function get instance() : GammaManager
      {
         if(_inst == null)
         {
            _inst = new GammaManager();
         }
         return _inst;
      }
      
      public function init() : void
      {
         if(false)
         {
            LayerManager.stage.addEventListener(KeyboardEvent.KEY_UP,this.onUp);
         }
      }
      
      private function onUp(param1:KeyboardEvent) : void
      {
         var _loc2_:Number = Number(DateUtil.getServerTimeInMS());
         if(_loc2_ - this._lastUpTime > 1000)
         {
            this._inputSeq = [];
         }
         this._lastUpTime = _loc2_;
         this._inputSeq.push(param1.keyCode);
         this.checkAndShow();
      }
      
      private function checkAndShow() : void
      {
         if(this._inputSeq.length != OPEN_SEQ.length)
         {
            return;
         }
         var _loc1_:int = 0;
         while(_loc1_ < this._inputSeq.length)
         {
            if(this._inputSeq[_loc1_] != OPEN_SEQ[_loc1_])
            {
               return;
            }
            _loc1_++;
         }
         this.showMainPanel();
      }
      
      private function showMainPanel() : void
      {
         new GammaMainPanel().show();
      }
   }
}

