// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.battlebackground
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.geom.Rectangle;
   import flash.system.ApplicationDomain;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.material.ViewCreatorBase;
   
   internal class BattleBackgroundCreator extends ViewCreatorBase
   {
      
      public static const WIDE_POSTER:Boolean = true;
      
      private static const ICON_SIZE:int = 60;
      
      private var _isWidePoster:Boolean;
      
      public function BattleBackgroundCreator(param1:Boolean = false)
      {
         super(MaterialTypes.BATTLE_BACKGROUND);
         this._isWidePoster = param1;
         this.viewPrefix = "mmo.battlebackground.BgTiny_";
         this.viewUrl = "battlebackground/tiny/bgtiny_";
      }
      
      override public function getView(param1:int, param2:Function = null, param3:* = null, param4:int = 0, param5:int = 0, param6:Boolean = true, param7:ApplicationDomain = null, param8:MovieClip = null) : MaterialViewContainer
      {
         var useIcon:Boolean = false;
         var targetWidth:int = 0;
         var targetHeight:int = 0;
         var id:int = param1;
         var callback:Function = param2;
         var thisObject:* = param3;
         var width:int = param4;
         var height:int = param5;
         var autoLoad:Boolean = param6;
         var domain:ApplicationDomain = param7;
         var extRes:MovieClip = param8;
         useIcon = !this._isWidePoster && (width == 0 && height == 0 || width > 0 && height > 0);
         targetWidth = width > 0 ? width : ICON_SIZE;
         targetHeight = height > 0 ? height : ICON_SIZE;
         return super.getView(id,function(param1:MaterialViewContainer):void
         {
            if(useIcon)
            {
               cropToFill(param1.getChildByName("view"),param1,targetWidth,targetHeight);
            }
            if(callback != null)
            {
               callback.apply(thisObject,[param1]);
            }
         },this,useIcon ? targetWidth : width,useIcon ? targetHeight : height,autoLoad,domain,extRes);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         var view:DisplayObject;
         var icon:Sprite = null;
         var id:int = param1;
         var callback:Function = param2;
         var thisObj:* = param3;
         var domain:ApplicationDomain = param4;
         if(this._isWidePoster)
         {
            return super.getView2D(id,callback,thisObj,domain);
         }
         icon = new Sprite();
         view = super.getView2D(id,function(param1:int, param2:DisplayObject, param3:ApplicationDomain):void
         {
            icon.addChild(param2);
            cropToFill(param2,icon,ICON_SIZE,ICON_SIZE);
            if(callback != null)
            {
               callback.apply(thisObj,[param1,icon,param3]);
            }
         },this,domain);
         return view == null ? null : icon;
      }
      
      private function cropToFill(param1:DisplayObject, param2:Sprite, param3:int, param4:int) : void
      {
         if(param1 == null || param1.width <= 0 || param1.height <= 0)
         {
            return;
         }
         var _loc5_:Number = Math.max(param3 / param1.width,param4 / param1.height);
         param1.scaleX *= _loc5_;
         param1.scaleY *= _loc5_;
         var _loc6_:Rectangle = param1.getBounds(param2);
         param1.x += (param3 - _loc6_.width) / 2 - _loc6_.x;
         param1.y += (param4 - _loc6_.height) / 2 - _loc6_.y;
         param2.scrollRect = new Rectangle(0,0,param3,param4);
      }
   }
}

