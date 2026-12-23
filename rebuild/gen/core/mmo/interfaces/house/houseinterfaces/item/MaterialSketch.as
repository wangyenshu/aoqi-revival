// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.house.houseinterfaces.item
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.utils.getDefinitionByName;
   import mmo.interfaces.IDispose;
   
   public class MaterialSketch extends Sprite implements IDispose
   {
      
      private var _realSketch:DisplayObject;
      
      private var _loadingIcon:MovieClip;
      
      private var _userMaterialWrap:UserMaterialWrap;
      
      protected var _viewWidth:int;
      
      protected var _viewHeight:int;
      
      public function MaterialSketch(param1:UserMaterialWrap, param2:int, param3:int)
      {
         super();
         this._userMaterialWrap = param1;
         var _loc4_:Class = getDefinitionByName("mmo.housecommon.SketchLoadingIcon") as Class;
         this._loadingIcon = new _loc4_();
         this.addChild(this._loadingIcon);
         this._viewWidth = param2;
         this._viewHeight = param3;
         this.setCenter(this._loadingIcon);
      }
      
      private function setCenter(param1:DisplayObject, param2:int = 0) : void
      {
         var _loc3_:Number = this._viewWidth - param2 * 2;
         var _loc4_:Number = this._viewHeight - param2 * 2;
         var _loc5_:Number = _loc3_ / param1.width;
         var _loc6_:Number = _loc4_ / param1.height;
         if(_loc5_ < _loc6_)
         {
            param1.scaleX = _loc5_;
            param1.scaleY = _loc5_;
            param1.x = param2;
            param1.y = param2 + (_loc4_ - param1.height) / 2;
         }
         else
         {
            param1.scaleY = _loc6_;
            param1.scaleX = _loc6_;
            param1.x = param2 + (_loc3_ - param1.width) / 2;
            param1.y = param2;
         }
      }
      
      protected function onCreatedRealSketch(param1:DisplayObject) : void
      {
         this._loadingIcon.gotoAndStop(1);
         this.removeChild(this._loadingIcon);
         this._realSketch = param1;
         this.addChild(this._realSketch);
         this.setCenter(this._realSketch);
      }
      
      public function get userMaterialWrap() : UserMaterialWrap
      {
         return this._userMaterialWrap;
      }
      
      public function dispose() : void
      {
         if(this._realSketch != null)
         {
            this.removeChild(this._realSketch);
            this._realSketch = null;
         }
      }
   }
}

