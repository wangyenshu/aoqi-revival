// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.homeland
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.geom.Rectangle;
   import flash.system.ApplicationDomain;
   import mmo.common.DisplayUtil;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.material.MaterialViewCacher;
   import mmo.material.ViewCreatorBase;
   
   public class HomelandItemCreator extends ViewCreatorBase
   {
      
      private const maxWidthOrHeight:int = 140;
      
      private const CLS_ARR:Array = [null,null,null,"mmo.homeland.map.middle.decorates.Decorate"];
      
      private const URL_ARR:Array = [null,null,null,"homeland/map/middle/decorates/decorate"];
      
      private var _pid:int;
      
      public function HomelandItemCreator()
      {
         super(MaterialTypes.HOMELAND_ITEM);
      }
      
      override public function getView(param1:int, param2:Function = null, param3:* = null, param4:int = 0, param5:int = 0, param6:Boolean = true, param7:ApplicationDomain = null, param8:MovieClip = null) : MaterialViewContainer
      {
         var res:MaterialViewContainer;
         var id:int = param1;
         var callback:Function = param2;
         var thisObject:* = param3;
         var width:int = param4;
         var height:int = param5;
         var autoLoad:Boolean = param6;
         var domain:ApplicationDomain = param7;
         var extRes:MovieClip = param8;
         var afterLoad:Function = function(param1:MaterialViewContainer):void
         {
            var _loc2_:Rectangle = null;
            var _loc3_:MovieClip = param1.getChildAt(0) as MovieClip;
            var _loc4_:Number = maxWidthOrHeight / _loc3_.width;
            if(maxWidthOrHeight / _loc3_.height < _loc4_)
            {
               _loc4_ = maxWidthOrHeight / _loc3_.height;
            }
            DisplayUtil.stop(_loc3_);
            _loc3_.scaleX = _loc4_;
            _loc3_.scaleY = _loc4_;
            _loc2_ = _loc3_.getBounds(param1);
            _loc3_.x -= (_loc2_.left + _loc2_.right) / 2;
            _loc3_.y -= (_loc2_.top + _loc2_.bottom) / 2;
            if(callback != null)
            {
               callback.apply(thisObject,[param1]);
            }
         };
         this._pid = id / 10000;
         id %= 10000;
         this.viewPrefix = this.CLS_ARR[this._pid];
         this.viewUrl = this.URL_ARR[this._pid];
         if(domain == null)
         {
            domain = MaterialViewCacher.instance.getCache(this.materialType);
         }
         res = new MaterialViewContainer(id,getClassName(id) + "_1",getFileName(id),callback,thisObject,width,height,autoLoad,domain);
         return res;
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         return new Sprite();
      }
   }
}

