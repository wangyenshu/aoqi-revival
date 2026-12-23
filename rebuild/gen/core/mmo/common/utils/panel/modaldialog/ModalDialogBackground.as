// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.panel.modaldialog
{
   import flash.display.Sprite;
   import mmo.loader.common.datastructures.HashMap;
   
   public class ModalDialogBackground
   {
      
      private static var _instance:ModalDialogBackground;
      
      private var _backgroundMap:HashMap;
      
      private const GRAY_KEY:String = "gray";
      
      private const CLARITY_KEY:String = "clarity";
      
      public function ModalDialogBackground()
      {
         super();
         this._backgroundMap = new HashMap();
      }
      
      public static function getInstance() : ModalDialogBackground
      {
         if(_instance == null)
         {
            _instance = new ModalDialogBackground();
         }
         return _instance;
      }
      
      public function getBackground(param1:String, param2:Boolean) : Sprite
      {
         var _loc3_:String = param2 ? this.GRAY_KEY : this.CLARITY_KEY;
         var _loc4_:String = param1 + "_" + _loc3_;
         var _loc5_:Sprite = Sprite(this._backgroundMap.getValue(_loc4_));
         if(_loc5_ == null)
         {
            _loc5_ = this.newBackground(param2);
            this._backgroundMap.add(_loc4_,_loc5_);
         }
         this.removeBackground(param1,param2);
         return _loc5_;
      }
      
      public function removeBackground(param1:String, param2:Boolean) : void
      {
         if(param2)
         {
            this.removeSprite(Sprite(this._backgroundMap.getValue(param1 + "_" + this.GRAY_KEY)));
         }
         else
         {
            this.removeSprite(Sprite(this._backgroundMap.getValue(param1 + "_" + this.CLARITY_KEY)));
         }
      }
      
      private function newBackground(param1:Boolean) : Sprite
      {
         var _loc3_:Number = NaN;
         var _loc2_:Sprite = new Sprite();
         if(param1)
         {
            _loc3_ = 0.6;
         }
         else
         {
            _loc3_ = 0;
         }
         _loc2_.graphics.beginFill(0,_loc3_);
         _loc2_.graphics.drawRect(0,0,960,560);
         _loc2_.graphics.endFill();
         return _loc2_;
      }
      
      private function removeSprite(param1:Sprite) : void
      {
         if(param1 != null && param1.parent != null)
         {
            param1.parent.removeChild(param1);
         }
      }
      
      public function dispose() : void
      {
         this._backgroundMap.clear();
      }
   }
}

