// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.flipscene.helper.flip
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import mmo.interfaces.IDispose;
   
   public class FlipHelper implements IDispose
   {
      
      private var _layerAry:Array = [];
      
      private var _bActive:Boolean;
      
      public function FlipHelper()
      {
         super();
      }
      
      public function get bActive() : Boolean
      {
         return this._bActive;
      }
      
      public function addLayer(param1:Sprite) : void
      {
         if(param1 in this._layerAry)
         {
            return;
         }
         this._layerAry.push(param1);
         if(this._bActive)
         {
            this.flipSingal(param1);
         }
      }
      
      public function removeLayer(param1:Sprite) : void
      {
         if(!(param1 in this._layerAry))
         {
            return;
         }
         var _loc2_:int = this._layerAry.indexOf(param1);
         this._layerAry.splice(_loc2_,1);
      }
      
      public function dispose() : void
      {
         if(this._bActive)
         {
            this.deactiveFlip();
         }
         this._layerAry.splice(0,this._layerAry.length);
         this._layerAry = null;
      }
      
      public function activeFlip() : void
      {
         if(!this._bActive)
         {
            this._bActive = true;
            this.flipAry(this._layerAry);
         }
      }
      
      public function deactiveFlip() : void
      {
         if(this._bActive)
         {
            this._bActive = false;
            this.flipAry(this._layerAry);
         }
      }
      
      private function flipAry(param1:Array) : void
      {
         var _loc2_:DisplayObject = null;
         for each(_loc2_ in param1)
         {
            this.flipSingal(_loc2_);
         }
      }
      
      private function flipSingal(param1:DisplayObject) : void
      {
         param1.scaleY = -1;
         param1.y += 560;
      }
   }
}

