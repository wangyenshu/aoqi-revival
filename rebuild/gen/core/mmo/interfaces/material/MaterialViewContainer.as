// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.IOErrorEvent;
   import flash.system.ApplicationDomain;
   import mmo.common.DisplayUtil;
   import mmo.common.Loading;
   import mmo.loader.domain.ApplicationDomainGetter;
   import mmo.loader.scheduler.ResPriority;
   import mmo.loader.scheduler.ResScheduler;
   
   public class MaterialViewContainer extends Sprite
   {
      
      private var id:int;
      
      private var callback:Function;
      
      private var thisObject:*;
      
      private var _width:int;
      
      private var _height:int;
      
      private var clsName:String;
      
      private var fileName:String;
      
      private var domain:ApplicationDomain;
      
      private var waitMc:Sprite;
      
      private var _isGuardStone:Boolean;
      
      private var _autoMoveWaitMc:Boolean;
      
      private var _extRes:MovieClip;
      
      public function MaterialViewContainer(param1:int, param2:String, param3:String, param4:Function = null, param5:* = null, param6:int = 0, param7:int = 0, param8:Boolean = true, param9:ApplicationDomain = null, param10:Boolean = true, param11:MovieClip = null)
      {
         super();
         this.id = param1;
         this.clsName = param2;
         this.fileName = param3;
         this.callback = param4;
         this.thisObject = param5;
         this._width = param6;
         this._height = param7;
         this._isGuardStone = param3 == "guardstone/view";
         this.domain = param9 != null ? param9 : ApplicationDomainGetter.getTempDomain();
         this._autoMoveWaitMc = param10;
         this._extRes = param11;
         if(param8)
         {
            this.load();
         }
      }
      
      public function startLoad() : void
      {
         this.load();
      }
      
      private function load() : void
      {
         var cls:Class = null;
         var view:DisplayObject = null;
         if(this.domain.hasDefinition(this.clsName))
         {
            cls = this.domain.getDefinition(this.clsName) as Class;
            view = new cls() as DisplayObject;
            this.onGetView(view);
         }
         else
         {
            Loading.prepareViewLoaderWaitingMovie(function():*
            {
               loadView();
            });
         }
      }
      
      private function loadView() : void
      {
         this.waitMc = Loading.createViewLoaderWaitingMovie();
         DisplayUtil.scaleDisplay(this.waitMc,this._width,this._height);
         if(this._autoMoveWaitMc)
         {
            this.waitMc.x = this._width == 0 ? 30 : this._width / 2;
            this.waitMc.y = this._height == 0 ? 30 : this._height / 2;
         }
         this.addChild(this.waitMc);
         ResScheduler.getResource(this.fileName,this.onGetView,this.clsName,this.onIOError,null,ResPriority.NORMAL,false,this.domain);
      }
      
      private function onGetView(param1:DisplayObject) : void
      {
         DisplayUtil.stopAndRemove(this.waitMc);
         DisplayUtil.scaleDisplay(param1,this._width,this._height);
         MaterialViewContainerLoadHandlerFactory.handle(param1,this.fileName,this.id);
         param1.name = "view";
         this.addChild(param1);
         if(this.callback != null)
         {
            this.callback.apply(this.thisObject,[this]);
         }
         this.callback = null;
         this.thisObject = null;
         this.waitMc = null;
         this.domain = null;
      }
      
      private function onIOError(param1:IOErrorEvent) : void
      {
         var _loc2_:Sprite = null;
         var _loc3_:Sprite = null;
         if(this.fileName.indexOf("randomguardstone") == 0)
         {
            ResScheduler.getResource("randomguardstone/view0",this.onGetView,"mmo.randomguardstone.view0",null,null,ResPriority.NORMAL,false,this.domain);
         }
         else
         {
            _loc2_ = new Sprite();
            _loc3_ = Loading.createViewLoaderWaitingMovie();
            _loc2_.addChild(_loc3_);
            if(this._autoMoveWaitMc)
            {
               _loc3_.x = this._width == 0 ? 30 : this._width / 2;
               _loc3_.y = this._height == 0 ? 30 : this._height / 2;
            }
            this.onGetView(_loc2_);
         }
      }
   }
}

