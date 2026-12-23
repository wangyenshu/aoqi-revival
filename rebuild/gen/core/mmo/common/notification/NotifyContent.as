// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.notification
{
   import com.fairygui.GComponent;
   import com.fairygui.GRichTextField;
   import com.greensock.TweenLite;
   import mmo.loader.Loader;
   import mmo.loader.LoaderContainer;
   import mmo.loader.layer.LayerManager;
   
   public class NotifyContent extends GComponent
   {
      
      protected var _res:GComponent;
      
      protected var _message:String;
      
      protected var _endTime:Number;
      
      private var _inited:Boolean = false;
      
      private var _targetY:Number;
      
      private var _isBaseLayer:Boolean = true;
      
      public function NotifyContent(param1:String, param2:Boolean = true)
      {
         super();
         this._message = param1;
         this._isBaseLayer = param2;
      }
      
      public function init() : void
      {
         this._res = Loader.createObject(this.getUrl(),this.getCls()).asCom;
         this._inited = true;
      }
      
      protected function getUrl() : String
      {
         return "common/tips/tips.fui";
      }
      
      protected function getCls() : String
      {
         return "NotifyQueue";
      }
      
      public function addContent() : void
      {
         this._endTime = new Date().getTime() + 2000;
         this.update();
         this.addContentMove();
      }
      
      protected function addContentMove() : void
      {
         this.res.touchable = false;
         this.res.x = LoaderContainer.stageWidth / 2;
         this.res.y = LoaderContainer.stageHeight / 2;
         this.res.setScale(0.8,0.8);
         this.res.alpha = 0;
         this._targetY = this.res.y;
         if(this._isBaseLayer)
         {
            LayerManager.getBaseTips().addChild(this.res.displayObject);
         }
         else
         {
            LayerManager.getFightingTop().addChild(this.res.displayObject);
         }
         TweenLite.to(this._res,0.2,{
            "scaleX":1,
            "scaleY":1,
            "alpha":1,
            "onComplete":function():void
            {
            }
         });
      }
      
      protected function update() : void
      {
         var _loc1_:GRichTextField = this._res.getChild("txt") as GRichTextField;
         _loc1_.text = this._message;
         if(_loc1_.textWidth < _loc1_.width)
         {
            _loc1_.width = _loc1_.textWidth;
         }
      }
      
      public function move() : void
      {
         if(!this._inited)
         {
            return;
         }
         this.res.alpha = 1;
         this.res.setScale(1,1);
         this.res.y = this._targetY;
         TweenLite.killTweensOf(this.res);
         this._targetY = this.res.y - (this.res.height + 4);
         TweenLite.to(this.res,0.2,{
            "y":this._targetY,
            "onComplete":function():void
            {
               _res.y = _targetY;
            }
         });
      }
      
      public function get endTime() : Number
      {
         return this._endTime;
      }
      
      public function get res() : GComponent
      {
         return this._res;
      }
      
      public function disposeRes() : void
      {
         if(Boolean(this._res) && Boolean(this._res.displayObject.parent))
         {
            TweenLite.killTweensOf(this._res);
            TweenLite.to(this._res,0.2,{
               "scaleX":0,
               "scaleY":0,
               "alpha":0,
               "onComplete":function():void
               {
                  _res.displayObject.parent.removeChild(_res.displayObject);
                  _res = null;
               }
            });
         }
      }
   }
}

