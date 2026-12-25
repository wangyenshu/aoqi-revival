// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.job
{
   import com.fairygui.GComponent;
   import com.fairygui.GObject;
   import flash.display.FrameLabel;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.system.ApplicationDomain;
   import flash.utils.getDefinitionByName;
   import mmo.common.DisplayUtil;
   import mmo.common.InstanceUtil;
   import mmo.common.loader.LoadResUtil;
   import mmo.interfaces.pet.data.PetJob;
   
   public class JobIcon
   {
      
      private static const URL:String = "interact/petattribute_res";
      
      private static const CLS_JOB_ICON:String = "mmo.interacthelper.jobtype_res";
      
      private var _container:*;
      
      private var _primeJobs:Array;
      
      private var _secondaryJobs:Array;
      
      private var _waitMovie:MovieClip;
      
      public function JobIcon(param1:*, param2:Array, param3:Array)
      {
         super();
         this._container = param1;
         this._primeJobs = param2.filter(JobIcon.validJob);
         this._secondaryJobs = param3.filter(JobIcon.validJob);
      }
      
      private static function validJob(param1:int, ... rest) : Boolean
      {
         return param1 > 0;
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeWaitMovie();
         this._container.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
         this._container = null;
      }
      
      public function add(param1:Number = 1, param2:ApplicationDomain = null, param3:Boolean = true, param4:Boolean = false, param5:Function = null) : void
      {
         var scale:Number = param1;
         var domain:ApplicationDomain = param2;
         var needWatiMovie:Boolean = param3;
         var isSimple:Boolean = param4;
         var callback:Function = param5;
         this.setView(domain,needWatiMovie,isSimple,function(param1:MovieClip):void
         {
            setMovie(scale,param1);
            callback && callback(param1);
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
         cls = CLS_JOB_ICON;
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
            initIcon(param1);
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
      
      private function initIcon(param1:MovieClip) : void
      {
         if(this._container == null)
         {
            return;
         }
         param1.gotoAndStop(this.findJobFrame(param1,this._primeJobs));
         var _loc2_:MovieClip = param1.getChildByName("base") as MovieClip;
         if(_loc2_ != null)
         {
            _loc2_.visible = this._secondaryJobs.length > 0;
            if(this._secondaryJobs.length > 0)
            {
               _loc2_.gotoAndStop(this.findJobFrame(_loc2_,this._secondaryJobs));
            }
         }
         if(this._container is GComponent)
         {
            this._container.addChild(new GObject(param1));
         }
         else
         {
            this._container.addChild(param1);
         }
      }
      
      private function findJobFrame(param1:MovieClip, param2:Array) : int
      {
         var i:int = 0;
         var f:FrameLabel = null;
         var frameName:String = null;
         var tmp:Array = null;
         var match:Boolean = false;
         var str:String = null;
         var mc:MovieClip = param1;
         var jobs:Array = param2;
         var arr:Array = mc.currentLabels;
         var frameNames:Array = jobs.map(function(param1:int, ... rest):String
         {
            return PetJob.valueOfId(param1).nameS;
         });
         i = 0;
         while(i < arr.length)
         {
            f = arr[i];
            if(f.name.indexOf("j") == 0)
            {
               frameName = f.name.substr(1);
               tmp = frameName.split("_");
               if(tmp.length == frameNames.length)
               {
                  match = true;
                  for each(str in frameNames)
                  {
                     if(tmp.indexOf(str) < 0)
                     {
                        match = false;
                        break;
                     }
                  }
                  if(match)
                  {
                     return f.frame;
                  }
               }
            }
            i++;
         }
         return 0;
      }
      
      private function setMovie(param1:Number, param2:MovieClip) : void
      {
         param2.scaleX = param2.scaleY = param1;
      }
      
      private function addWaitMovie() : void
      {
         var _loc1_:Class = getDefinitionByName("mmo.common.LoadingMovie") as Class;
         this._waitMovie = MovieClip(new _loc1_());
         DisplayUtil.middleDisplay(this._waitMovie,this._container.width,this._container.height);
         if(this._container is GComponent)
         {
            this._container.addChild(new GObject(this._waitMovie));
         }
         else
         {
            this._container.addChild(this._waitMovie);
         }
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

