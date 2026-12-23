// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.peticon
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.geom.Rectangle;
   import flash.system.ApplicationDomain;
   import flash.utils.getDefinitionByName;
   import mmo.common.DisplayUtil;
   import mmo.common.EventBinder;
   import mmo.common.utils.dt.BitmapDataWrapper;
   import mmo.common.utils.dt.Cache;
   import mmo.common.utils.dt.easyview.BitmapMovieClip;
   import mmo.common.utils.dt.logicstructs.CacheDomain;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.changepetskin.IChangePetSkinService;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.loader.error.InspectorErrorLog;
   import mmo.loader.error.InspectorErrorWatch;
   import mmo.loader.scheduler.ResPriority;
   import mmo.loader.scheduler.ResScheduler;
   
   public class PetIconBgContainer extends Sprite
   {
      
      private static const preMoviePostfix:String = "_BGPM";
      
      private static const normalPostfix:String = "_BG";
      
      private static const classPrefix:String = "mmo.pet.peticon";
      
      private static const CACHE_DOMAIN:CacheDomain = new CacheDomain(30,0);
      
      private static const ORG_DESIGN:Array = [-387.25,-474,960,440];
      
      private static const NEW_DESIGN:Array = [-407.25,-474,960,480];
      
      private var _faceId:int = -1;
      
      private var _bg:DisplayObject = null;
      
      private var _className:String = null;
      
      private var _waitMovie:MovieClip = null;
      
      private var _asBitmap:Boolean = false;
      
      private var _bitmapDataCache:Cache;
      
      private var _url:String;
      
      private var _domain:ApplicationDomain;
      
      private var _preMovie:Boolean;
      
      private var _isOrg:Boolean;
      
      private var _scale4Bitmap:Number;
      
      private var _bounds4Bitmap:Object;
      
      private var _smoothing4Bitmap:Boolean;
      
      private var _showPetIconFaceId:int = -1;
      
      public function PetIconBgContainer(param1:int, param2:Boolean = false, param3:Boolean = true, param4:Boolean = false, param5:Cache = null, param6:Boolean = true, param7:Number = 1, param8:Object = null, param9:Boolean = false)
      {
         super();
         this.addWaitMovie();
         this._faceId = param1;
         this._showPetIconFaceId = this.calcChangePetSkinFaceId(this._faceId);
         this._preMovie = param2;
         this._asBitmap = param4;
         this._bitmapDataCache = param5;
         this._isOrg = param6;
         this._scale4Bitmap = param7;
         this._bounds4Bitmap = param8;
         this._smoothing4Bitmap = param9;
         this._url = "peticon/peticon" + this._showPetIconFaceId;
         this._domain = new ApplicationDomain(ApplicationDomain.currentDomain);
         if(param1 == 0)
         {
            this.recordErrorLog("try get petIcon0");
            return;
         }
         if(param1 == -1)
         {
            this.recordErrorLog("try get petIcon-1");
            return;
         }
         if(param3)
         {
            this.startLoadBg();
         }
         addEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
      }
      
      private function recordErrorLog(param1:String) : void
      {
         var _loc2_:InspectorErrorLog = new InspectorErrorLog(new Error(param1));
         InspectorErrorWatch.instance.addErrorLog(_loc2_);
      }
      
      public function startLoadBg() : void
      {
         this._className = classPrefix + this._showPetIconFaceId + (this._preMovie ? preMoviePostfix : normalPostfix);
         if(this._domain.hasDefinition(this._className))
         {
            this.dispatchIconBg();
         }
         else
         {
            ResScheduler.getResource(this._url,this.onIconBgLoadCompleted,"",this.onIconBgLoadError,null,ResPriority.NORMAL,true,this._domain);
         }
      }
      
      public function playPreMovieForce() : void
      {
         DisplayUtil.clearContainer(this);
         this._preMovie = true;
         this.startLoadBg();
      }
      
      private function onIconBgLoadCompleted(param1:DisplayObject) : void
      {
         this.dispatchIconBg();
      }
      
      private function onIconBgLoadError(param1:IOErrorEvent) : void
      {
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         if(this._bg == null)
         {
            ResScheduler.cancel(this._url,this.onIconBgLoadCompleted);
         }
         removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
      }
      
      private function dispatchIconBg() : void
      {
         var icon:DisplayObject = null;
         var binder:EventBinder = null;
         this.removeWaitMovie();
         if(this.parent == null)
         {
            return;
         }
         icon = this.getNewIcon(this._className);
         this.addChild(icon);
         this.dispatchEvent(new PetIconEvent(PetIconEvent.ON_BG_LOADED,this._faceId,PetIconType.LARGE));
         if(this._className.indexOf(preMoviePostfix) > -1)
         {
            binder = new EventBinder(icon);
            binder.bind(icon,Event.ENTER_FRAME,function(param1:Event):*
            {
               if(MovieClip(icon).currentFrame == MovieClip(icon).totalFrames)
               {
                  removeChild(icon);
                  _className = classPrefix + _showPetIconFaceId + normalPostfix;
                  dispatchIconBg();
               }
            });
            binder.bind(icon,Event.REMOVED_FROM_STAGE,function(param1:Event):*
            {
               MovieClip(icon).stop();
               binder.unBindAll();
            });
         }
      }
      
      private function addWaitMovie() : void
      {
         var _loc1_:Class = getDefinitionByName("mmo.common.LoadingMovie") as Class;
         this._waitMovie = MovieClip(new _loc1_());
         DisplayUtil.middleDisplay(this._waitMovie,this.width,this.height);
         this._waitMovie.y -= 30;
         this.addChild(this._waitMovie);
      }
      
      private function removeWaitMovie() : void
      {
         if(null != this._waitMovie)
         {
            DisplayUtil.stopAndRemove(this._waitMovie);
            this._waitMovie = null;
         }
      }
      
      private function getNewIcon(param1:String) : DisplayObject
      {
         var rs:*;
         var cls:Class = null;
         var bmc:BitmapMovieClip = null;
         var largeBitmapData:Vector.<BitmapDataWrapper> = null;
         var totalFrame:int = 0;
         var bounds:Object = null;
         var className:String = param1;
         if(this._domain.hasDefinition(className))
         {
            cls = this._domain.getDefinition(className) as Class;
            rs = new cls() as DisplayObject;
            if(this._asBitmap && className.indexOf(preMoviePostfix) <= -1)
            {
               MovieClip(rs).mouseChildren = false;
               MovieClip(rs).mouseEnabled = false;
               largeBitmapData = null;
               totalFrame = Math.min((rs as MovieClip).totalFrames,50);
               bmc = new BitmapMovieClip(true,this._smoothing4Bitmap);
               bmc.cacheFrameInterval = 3;
               if(this._bitmapDataCache != null)
               {
                  largeBitmapData = this._bitmapDataCache.getOrCreate(className,function():Vector.<BitmapDataWrapper>
                  {
                     return new Vector.<BitmapDataWrapper>(totalFrame);
                  });
               }
               bounds = this._bounds4Bitmap;
               if(bounds == null)
               {
                  bounds = function(param1:MovieClip):Rectangle
                  {
                     if(param1.getChildByName("bounds") != null)
                     {
                        return param1.getChildByName("bounds").getBounds(param1);
                     }
                     var _loc2_:Rectangle = param1.getBounds(param1);
                     if(param1.scaleX > 1)
                     {
                        _loc2_.x *= param1.scaleX + 0.1;
                        _loc2_.y *= param1.scaleX + 0.1;
                        _loc2_.width *= param1.scaleX + 0.1;
                        _loc2_.height *= param1.scaleX + 0.1;
                     }
                     var _loc3_:* = _isOrg ? ORG_DESIGN : NEW_DESIGN;
                     var _loc4_:Number = Number(_loc3_[0]);
                     var _loc5_:Number = Number(_loc3_[1]);
                     var _loc6_:Number = Number(_loc3_[2]);
                     var _loc7_:Number = Number(_loc3_[3]);
                     if(_loc2_.y < _loc4_)
                     {
                        _loc2_.y = _loc4_;
                     }
                     if(_loc2_.height > _loc7_)
                     {
                        _loc2_.height = _loc7_;
                     }
                     if(_loc2_.x < _loc5_)
                     {
                        _loc2_.x = _loc5_;
                     }
                     if(_loc2_.width > _loc6_)
                     {
                        _loc2_.width = _loc6_;
                     }
                     return _loc2_;
                  };
               }
               bmc.setBitmapDatasDynamic(largeBitmapData,rs,this._scale4Bitmap,bounds,totalFrame);
               rs = bmc;
            }
            return rs;
         }
         throw new Error("Can not find " + className + " in " + this._url);
      }
      
      private function calcChangePetSkinFaceId(param1:int) : int
      {
         var _loc4_:IChangePetSkinService = null;
         var _loc5_:int = 0;
         if((param1 + "").length > 4)
         {
            return param1;
         }
         var _loc2_:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService);
         var _loc3_:PetDictionaryDataItem = _loc2_.getDataItemByRaceId(param1);
         if(Boolean(_loc3_) && _loc3_.isSkin())
         {
            if(_loc3_.isMultipleForm())
            {
               return param1;
            }
            _loc4_ = ServiceContainer.getService(IChangePetSkinService);
            if(_loc4_.getGroupAllSkinIdByOne(param1).length == 0)
            {
               return param1;
            }
            _loc5_ = _loc4_.getLatestRaceIdByRaceId(param1);
            return _loc5_ || param1;
         }
         return param1;
      }
      
      public function setMirror(param1:Boolean) : void
      {
         var _loc2_:Array = this._isOrg ? ORG_DESIGN : NEW_DESIGN;
         var _loc3_:Number = Number(_loc2_[1]);
         var _loc4_:Number = Number(_loc2_[2]);
         var _loc5_:Number = _loc3_ + _loc4_ * 0.5;
         if(param1)
         {
            this.scaleX = -1;
            this.x = 2 * _loc5_ - this.x;
         }
         else
         {
            this.scaleX = 1;
            this.x = 0;
         }
      }
   }
}

