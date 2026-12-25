// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.era
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.system.ApplicationDomain;
   import flash.utils.getDefinitionByName;
   import mmo.common.DisplayUtil;
   import mmo.common.InstanceUtil;
   import mmo.common.loader.LoadResUtil;
   
   public class EraIcon
   {
      
      private static const URL:String = "interact/petattribute_res";
      
      private static const CLS:String = "mmo.interacthelper.petera_res";
      
      private var _container:Sprite;
      
      private var _era:int;
      
      private var _waitMovie:MovieClip;
      
      private var _width:Number;
      
      private var _height:Number;
      
      public function EraIcon(param1:Sprite)
      {
         super();
         this._container = param1;
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeWaitMovie();
         this._container.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
         this._container = null;
      }
      
      public function add(param1:int, param2:Number, param3:Number, param4:ApplicationDomain = null, param5:Boolean = true) : void
      {
         var era:int = param1;
         var width:Number = param2;
         var height:Number = param3;
         var domain:ApplicationDomain = param4;
         var needWatiMovie:Boolean = param5;
         this.setView(era,domain,needWatiMovie,function(param1:MovieClip):void
         {
            setMovie(width,height,param1);
         });
      }
      
      private function getView(param1:ApplicationDomain = null, param2:Boolean = true, param3:Function = null) : void
      {
         var cls:String;
         var view:MovieClip = null;
         var domain:ApplicationDomain = param1;
         var needWatiMovie:Boolean = param2;
         var callback:Function = param3;
         if(domain == null)
         {
            domain = ApplicationDomain.currentDomain;
         }
         cls = CLS;
         if(domain.hasDefinition(cls))
         {
            view = InstanceUtil.getInstance(cls,domain) as MovieClip;
            callback && callback(view);
         }
         else
         {
            this.load(cls,domain,needWatiMovie,function(param1:MovieClip):void
            {
               callback && callback(param1);
            });
         }
      }
      
      public function setView(param1:int, param2:ApplicationDomain = null, param3:Boolean = true, param4:Function = null) : void
      {
         var era:int = param1;
         var domain:ApplicationDomain = param2;
         var needWatiMovie:Boolean = param3;
         var callback:Function = param4;
         this.getView(domain,needWatiMovie,function(param1:MovieClip):void
         {
            initMovie(param1,era);
            callback && callback(param1);
         });
      }
      
      private function load(param1:String, param2:ApplicationDomain, param3:Boolean = true, param4:Function = null) : void
      {
         var cls:String = param1;
         var domain:ApplicationDomain = param2;
         var needWatiMovie:Boolean = param3;
         var callback:Function = param4;
         if(needWatiMovie)
         {
            this.addWaitMovie();
         }
         LoadResUtil.getResInDomian(URL,cls,function(param1:MovieClip):void
         {
            removeWaitMovie();
            callback && callback(param1);
         },domain,false);
      }
      
      private function initMovie(param1:MovieClip, param2:int) : void
      {
         if(this._container == null)
         {
            return;
         }
         this._container.addChild(param1);
         this._era = param2;
         var _loc3_:int = this._era;
         param1.gotoAndStop(_loc3_);
      }
      
      private function setMovie(param1:Number, param2:Number, param3:MovieClip) : void
      {
         this._width = param1;
         this._height = param2;
         DisplayUtil.scaleDisplay(this._container,this._width,this._height);
         DisplayUtil.middleDisplay(param3,this._width,this._height);
      }
      
      private function addWaitMovie() : void
      {
         var _loc1_:Class = getDefinitionByName("mmo.common.LoadingMovie") as Class;
         this._waitMovie = MovieClip(new _loc1_());
         DisplayUtil.middleDisplay(this._waitMovie,this._container.width,this._container.height);
         this._container.addChild(this._waitMovie);
      }
      
      private function removeWaitMovie() : void
      {
         if(null != this._waitMovie)
         {
            DisplayUtil.stopAndRemove(this._waitMovie);
            this._waitMovie = null;
         }
      }
   }
}

