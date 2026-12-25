// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.atrribute
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.system.ApplicationDomain;
   import flash.utils.getDefinitionByName;
   import mmo.common.DisplayUtil;
   import mmo.common.InstanceUtil;
   import mmo.common.loader.LoadResUtil;
   
   public class AttributeIcon
   {
      
      private static const URL:String = "interact/petattribute_res";
      
      private static const CLS:String = "mmo.interacthelper.racetype_res1";
      
      private static const S_CLS:String = "mmo.interacthelper.racetype_res_s";
      
      private var _container:Sprite;
      
      private var _attribute:int;
      
      private var _waitMovie:MovieClip;
      
      private var _width:Number;
      
      private var _height:Number;
      
      public function AttributeIcon(param1:Sprite, param2:int)
      {
         super();
         this._container = param1;
         this._attribute = param2;
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeWaitMovie();
         this._container.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
         this._container = null;
      }
      
      public function add(param1:Number, param2:Number, param3:ApplicationDomain = null, param4:Boolean = true, param5:Boolean = false) : void
      {
         var width:Number = param1;
         var height:Number = param2;
         var domain:ApplicationDomain = param3;
         var needWatiMovie:Boolean = param4;
         var isSimple:Boolean = param5;
         this.setView(domain,needWatiMovie,isSimple,function(param1:MovieClip):void
         {
            setMovie(width,height,param1);
         });
      }
      
      private function getView(param1:ApplicationDomain = null, param2:Boolean = true, param3:Boolean = false, param4:Function = null) : void
      {
         var cls:String;
         var view:MovieClip = null;
         var domain:ApplicationDomain = param1;
         var needWatiMovie:Boolean = param2;
         var isSimple:Boolean = param3;
         var callback:Function = param4;
         if(domain == null)
         {
            domain = ApplicationDomain.currentDomain;
         }
         cls = isSimple ? S_CLS : CLS;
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
      
      public function setView(param1:ApplicationDomain = null, param2:Boolean = true, param3:Boolean = false, param4:Function = null) : void
      {
         var domain:ApplicationDomain = param1;
         var needWatiMovie:Boolean = param2;
         var isSimple:Boolean = param3;
         var callback:Function = param4;
         this.getView(domain,needWatiMovie,isSimple,function(param1:MovieClip):void
         {
            initMovie(param1);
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
      
      private function initMovie(param1:MovieClip) : void
      {
         if(this._container == null)
         {
            return;
         }
         this._container.addChild(param1);
         var _loc2_:int = this._attribute % 10000;
         param1.gotoAndStop(_loc2_);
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

