// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
// REVIVAL: patched (tools/data/core-patches.json): the later container shows a waiting movie of a later mmo.common.Loading (a Sprite there, a Bitmap in the 2014 library) while a 精灵's picture loads; without it the class compiles, and the pictures of 精灵 (bag, choosers, cards) show instead of a stub that showed nothing.
package mmo.interfaces.pet.peticon
{
   import com.adobe.utils.StringUtil;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.display.Loader;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.SecurityErrorEvent;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.net.URLRequest;
   import flash.system.ApplicationDomain;
   import flash.system.LoaderContext;
   import mmo.common.DisplayUtil;
   import mmo.common.EventBinder;
   import mmo.common.Loading;
   import mmo.common.icon.PetMarkIcon;
   import mmo.common.utils.dt.BitmapDataWrapper;
   import mmo.common.utils.dt.Cache;
   import mmo.common.utils.dt.easyview.BitmapMovieClip;
   import mmo.common.utils.dt.logicstructs.CacheDomain;
   import mmo.interfaces.IDispose;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.changepetskin.IChangePetSkinService;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.loader.LoaderContainer;
   import mmo.loader.SpineLoader;
   import mmo.loader.error.InspectorErrorLog;
   import mmo.loader.error.InspectorErrorWatch;
   import mmo.loader.scheduler.ResPriority;
   import mmo.loader.scheduler.ResScheduler;
   
   public class PetIconContainer extends Sprite implements IDispose
   {
      
      private static const classPrefix:String = "mmo.pet.peticon";
      
      private static const SPINE_LARGE_URL:String = "peticon/large/peticon%d";
      
      private static const CACHE_DOMAIN:CacheDomain = new CacheDomain(30,0);
      
      private static const CACHE_DOMAIN_TINY:CacheDomain = new CacheDomain(100,20);
      
      private static const SPECIAL_RES_FLAG:int = 10000;
      
      private var faceId:int = -1;
      
      private var petIconType:int = -1;
      
      private var _weight:Number = 0;
      
      private var _height:Number = 0;
      
      private var _largeAsBitmap:Boolean = false;
      
      private var _largeScale:Object = null;
      
      private var _largeBounds:Object = null;
      
      private var _largeBitmapDataCache:Cache;
      
      private var _largeBitmapSmoothing:Boolean = false;
      
      private var defaultClassName:String = null;
      
      private var className:String = null;
      
      private var icon:DisplayObject = null;
      
      private var waitMovie:Sprite = null;
      
      private var _url:String;
      
      private var _domain:ApplicationDomain;
      
      private var _isSpine:Boolean = false;
      
      private var _rectangleLoader:Loader;
      
      private var _rectangleBinder:EventBinder;
      
      private var _rectangleLoading:Boolean = false;
      
      private var _rectangleBitmapData:BitmapData;
      
      private var _autoAddIconFlag:Boolean;
      
      private var _pIconPoint:Point;
      
      private var _showPetIconFaceId:int = -1;
      
      public function PetIconContainer(param1:int, param2:int, param3:Number, param4:Number, param5:Boolean = true, param6:Boolean = false, param7:Object = 1, param8:Object = null, param9:Boolean = true, param10:Cache = null, param11:Boolean = true, param12:* = false)
      {
         super();
         this.addWaitMovie();
         this.faceId = this.calcAvailableFaceId(param1);
         this._showPetIconFaceId = this.calcChangePetSkinFaceId(this.faceId);
         this.petIconType = param2;
         this._weight = param3;
         this._height = param4;
         this._largeAsBitmap = param6;
         this._largeScale = param7;
         this._largeBounds = param8;
         this._largeBitmapDataCache = param10;
         this._largeBitmapSmoothing = param12;
         this._autoAddIconFlag = param11;
         this._pIconPoint = null;
         this.defaultClassName = this.getDefaultClassName(param2);
         this.className = this.getClassName(param2);
         if(param2 == PetIconType.RECTANGLE_OF_H5_RES)
         {
            this._url = this.getRectangleOfH5ResUrl();
         }
         else if(PetIconTinyConfig.isTinyIconAvailible(this.faceId) && (param2 == PetIconType.FANG || param2 == PetIconType.FORMATION || param2 == PetIconType.SMALL || param2 == PetIconType.FIGHT || param2 == PetIconType.RECTANGLE))
         {
            this._url = "peticon/split/tinypeticon" + this._showPetIconFaceId;
            this._domain = CACHE_DOMAIN_TINY.getDomain(this._url);
         }
         else
         {
            this._url = "peticon/peticon" + this._showPetIconFaceId;
            this._domain = CACHE_DOMAIN.getDomain(this._url);
         }
         if(param1 == -1)
         {
            this.recordErrorLog("try get petIcon-1");
            return;
         }
         if(param5)
         {
            this.loadIcon();
         }
         if(param9)
         {
            addEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
         }
      }
      
      private function recordErrorLog(param1:String) : void
      {
         var _loc2_:InspectorErrorLog = new InspectorErrorLog(new Error(param1));
         InspectorErrorWatch.instance.addErrorLog(_loc2_);
      }
      
      private function calcAvailableFaceId(param1:int) : int
      {
         var _loc2_:IPetDataService = ServiceContainer.getService(IPetDataService);
         var _loc3_:Array = _loc2_.getAvailablePetIconFaceIdAfter10000();
         var _loc4_:Boolean = _loc3_.indexOf(param1) == -1 ? false : true;
         var _loc5_:int = param1;
         if(param1 >= SPECIAL_RES_FLAG && !_loc4_)
         {
            _loc5_ = param1 % SPECIAL_RES_FLAG;
         }
         return _loc5_;
      }
      
      private function calcChangePetSkinFaceId(param1:int) : int
      {
         var _loc4_:String = null;
         var _loc5_:IChangePetSkinService = null;
         var _loc6_:int = 0;
         if((param1 + "").length > 4)
         {
            return param1;
         }
         var _loc2_:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService);
         var _loc3_:PetDictionaryDataItem = _loc2_.getDataItemByRaceId(param1);
         if(Boolean(_loc3_))
         {
            if(_loc3_.isMultipleForm())
            {
               return param1;
            }
            _loc4_ = _loc3_.iconInfo();
            if(!StringUtil.isNullOrEmpty(_loc4_) && _loc4_.indexOf("#") >= 0)
            {
               if(_loc3_.isSkin())
               {
                  _loc5_ = ServiceContainer.getService(IChangePetSkinService);
                  if(_loc5_.getGroupAllSkinIdByOne(param1).length == 0)
                  {
                     return param1;
                  }
                  _loc6_ = _loc5_.getLatestRaceIdByRaceId(param1);
                  return _loc6_ || param1;
               }
            }
         }
         return param1;
      }
      
      private function getRectangleOfH5ResUrl() : String
      {
         var _loc2_:String = null;
         var _loc3_:Array = null;
         var _loc4_:String = null;
         var _loc1_:String = LoaderContainer.instance.stage.loaderInfo.url;
         if(/^file:\/\//i.test(_loc1_))
         {
            _loc2_ = "file:///D:/projectX-H5/bin/";
         }
         else
         {
            _loc3_ = /^[a-z][a-z0-9+.-]*:\/\/([^\/:?#]+)/i.exec(_loc1_);
            _loc4_ = _loc3_ == null ? "" : (_loc3_[1] as String).toLowerCase();
            if(_loc4_ == "pjx.com" || /\.pjx\.com$/.test(_loc4_))
            {
               _loc2_ = "https://www.pjx.com/h5/";
            }
            else
            {
               if(!(_loc4_ == "100bt.com" || /\.100bt\.com$/.test(_loc4_)))
               {
                  throw new Error("Unsupported host for H5 rectangle icon: " + _loc4_);
               }
               _loc2_ = "https://aoqi.100bt.com/h5/";
            }
         }
         return _loc2_ + "peticon/rectangle/peticon" + this._showPetIconFaceId + ".png";
      }
      
      private function getDefaultClassName(param1:int) : String
      {
         switch(param1)
         {
            case PetIconType.RECTANGLE_OF_H5_RES:
               return "";
            case PetIconType.FIGHT:
            case PetIconType.SMALL:
            case PetIconType.FANG:
            case PetIconType.FORMATION:
            case PetIconType.RECTANGLE:
               return this.getClassName(PetIconType.FANG);
            case PetIconType.LARGE:
               return this.getClassName(PetIconType.LARGE);
            case PetIconType.NO_POSTER:
               return this.getClassName(PetIconType.LARGE);
            default:
               throw new Error("petIconType错误:" + param1);
         }
      }
      
      private function getClassName(param1:int) : String
      {
         this._pIconPoint = null;
         switch(param1)
         {
            case PetIconType.RECTANGLE_OF_H5_RES:
               return "";
            case PetIconType.FIGHT:
               return classPrefix + this._showPetIconFaceId + "_F";
            case PetIconType.LARGE:
               return classPrefix + this._showPetIconFaceId + "_L";
            case PetIconType.SMALL:
               return classPrefix + this._showPetIconFaceId + "_S";
            case PetIconType.FANG:
               this._pIconPoint = new Point(5,-30);
               return classPrefix + this._showPetIconFaceId + "_A";
            case PetIconType.FORMATION:
               return classPrefix + this._showPetIconFaceId + "_B";
            case PetIconType.NO_POSTER:
               return classPrefix + this._showPetIconFaceId + "_N";
            case PetIconType.RECTANGLE:
               this._pIconPoint = new Point(30,-80);
               return classPrefix + this._showPetIconFaceId + "_R";
            default:
               throw new Error("petIconType错误:" + param1);
         }
      }
      
      public function startLoad() : void
      {
         this.loadIcon();
      }
      
      public function playAction(param1:int) : Boolean
      {
         var actionClsName:String;
         var cls:Class = null;
         var mov:MovieClip = null;
         var action:int = param1;
         if(this.petIconType != PetIconType.LARGE)
         {
            throw new Error("petIconType isn\'t large");
         }
         if(this.getChildByName("action") != null)
         {
            return false;
         }
         actionClsName = classPrefix + this.faceId + "_Action" + action;
         if(this._domain.hasDefinition(actionClsName))
         {
            cls = this._domain.getDefinition(actionClsName) as Class;
         }
         else if(this.petIconType != PetIconType.LARGE)
         {
            throw new Error("can\'t find cls:" + actionClsName);
         }
         this.icon.visible = false;
         mov = new cls() as MovieClip;
         mov.addFrameScript(mov.totalFrames - 1,function():void
         {
            mov.addFrameScript(mov.totalFrames - 1,null);
            mov.stop();
            mov.visible = false;
            DisplayUtil.stopAndRemove(mov);
            icon.visible = true;
         });
         mov.gotoAndPlay(1);
         mov.name = "action";
         this.addChild(mov);
         return true;
      }
      
      public function play() : void
      {
         if(this.icon is BitmapMovieClip)
         {
            (this.icon as BitmapMovieClip).play();
         }
      }
      
      public function stop() : void
      {
         if(this.icon is BitmapMovieClip)
         {
            (this.icon as BitmapMovieClip).stop();
         }
      }
      
      public function get isSpine() : Boolean
      {
         return this._isSpine;
      }
      
      public function dispose() : void
      {
         if(this.petIconType == PetIconType.RECTANGLE_OF_H5_RES)
         {
            this.clearRectangleLoader();
            this.removeWaitMovie();
            if(this.icon != null && this.icon.parent == this)
            {
               this.removeChild(this.icon);
            }
            this.icon = null;
            if(this._rectangleBitmapData != null)
            {
               this._rectangleBitmapData.dispose();
               this._rectangleBitmapData = null;
            }
         }
         if(this._isSpine)
         {
            SpineLoader.clear(this._url);
         }
      }
      
      private function loadIcon() : void
      {
         var petDict:IPetDictionaryDataService = null;
         if(this.petIconType == PetIconType.RECTANGLE_OF_H5_RES)
         {
            if(this._rectangleBitmapData != null)
            {
               if(this.icon == null)
               {
                  this.dispatchIcon(true);
               }
            }
            else
            {
               this.loadRectangleOfH5Res();
            }
            return;
         }
         if(this._domain.hasDefinition(this.defaultClassName))
         {
            this.dispatchIcon(true);
         }
         else
         {
            petDict = ServiceContainer.getService(IPetDictionaryDataService);
            if(this.petIconType == PetIconType.LARGE && petDict.getDataItemByRaceId(this.faceId).isSpine)
            {
               this._isSpine = true;
               this._url = StringUtil.format(SPINE_LARGE_URL,this.faceId);
               SpineLoader.load(this._url).then(function():*
               {
                  dispatchIcon();
               });
            }
            else
            {
               ResScheduler.getResource(this._url,this.onIconLoadCompleted,"",this.onIconLoadError,null,ResPriority.NORMAL,true,this._domain);
            }
         }
      }
      
      private function loadRectangleOfH5Res() : void
      {
         var self:PetIconContainer = null;
         if(this._rectangleLoader != null)
         {
            return;
         }
         this._rectangleLoader = new Loader();
         this._rectangleBinder = new EventBinder(null,this);
         self = this;
         this._rectangleBinder.bind(this._rectangleLoader.contentLoaderInfo,Event.COMPLETE,function(param1:Event):void
         {
            self.onRectangleLoadCompleted(param1);
         });
         this._rectangleBinder.bind(this._rectangleLoader.contentLoaderInfo,IOErrorEvent.IO_ERROR,function(param1:IOErrorEvent):void
         {
            self.onRectangleLoadFailed(param1);
         });
         this._rectangleBinder.bind(this._rectangleLoader.contentLoaderInfo,SecurityErrorEvent.SECURITY_ERROR,function(param1:SecurityErrorEvent):void
         {
            self.onRectangleLoadFailed(param1);
         });
         this._rectangleLoading = true;
         this._rectangleLoader.load(new URLRequest(this._url),new LoaderContext(true));
      }
      
      private function onRectangleLoadCompleted(param1:Event) : void
      {
         this._rectangleLoading = false;
         var _loc2_:Bitmap = this._rectangleLoader.content as Bitmap;
         if(_loc2_ == null)
         {
            this.onRectangleLoadFailed(new IOErrorEvent(IOErrorEvent.IO_ERROR,false,false,"Rectangle resource is not a bitmap."));
            return;
         }
         this._rectangleBitmapData = _loc2_.bitmapData.clone();
         this.clearRectangleLoader();
         this.dispatchIcon();
      }
      
      private function onRectangleLoadFailed(param1:Event) : void
      {
         this._rectangleLoading = false;
         this.clearRectangleLoader();
         this.removeWaitMovie();
         this.onIconLoadError(new IOErrorEvent(IOErrorEvent.IO_ERROR,false,false,param1.toString()));
      }
      
      private function clearRectangleLoader() : void
      {
         if(this._rectangleBinder != null)
         {
            this._rectangleBinder.unBindAll();
            this._rectangleBinder = null;
         }
         if(this._rectangleLoader != null)
         {
            if(this._rectangleLoading)
            {
               this._rectangleLoader.close();
            }
            this._rectangleLoader.unloadAndStop();
            this._rectangleLoader = null;
         }
         this._rectangleLoading = false;
      }
      
      private function onIconLoadCompleted(param1:DisplayObject) : void
      {
         this.dispatchIcon();
      }
      
      private function onIconLoadError(param1:IOErrorEvent) : void
      {
         this.dispatchEvent(new PetIconEvent(PetIconEvent.FAIL_LOAD_ICON,this.faceId,this.petIconType));
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         if(this.petIconType == PetIconType.RECTANGLE_OF_H5_RES)
         {
            this.clearRectangleLoader();
         }
         else if(this.icon == null)
         {
            ResScheduler.cancel(this._url,this.onIconLoadCompleted);
         }
         removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
      }
      
      private function dispatchIcon(param1:Boolean = false) : void
      {
         var _loc2_:Sprite = null;
         this.removeWaitMovie();
         if(!param1 && this.parent == null && !this.hasEventListener(PetIconEvent.ON_ICON_LOADED))
         {
            return;
         }
         this.icon = this.getNewIcon();
         if(this.petIconType == PetIconType.RECTANGLE_OF_H5_RES)
         {
            this.fitFormation(this.icon,this._weight,this._height);
         }
         else if(this.petIconType == PetIconType.FORMATION)
         {
            this.fitFormation(this.icon,this._height,this._weight);
         }
         else
         {
            DisplayUtil.scaleDisplay(this.icon,this._height,this._weight);
         }
         this.addChild(this.icon);
         if(this._autoAddIconFlag && this._pIconPoint != null)
         {
            _loc2_ = new Sprite();
            this.addChild(_loc2_);
            _loc2_.x = this._pIconPoint.x;
            _loc2_.y = this._pIconPoint.y;
            _loc2_.name = "petMarkIcon";
            PetMarkIcon.setMarkPetInfoIconFlag(_loc2_,this.faceId);
         }
         this.dispatchEvent(new PetIconEvent(PetIconEvent.ON_ICON_LOADED,this.faceId,this.petIconType));
      }
      
      private function getNewIcon() : DisplayObject
      {
         var cls:Class = null;
         var rs:* = undefined;
         var bitmap:Bitmap = null;
         var rectangleIcon:Sprite = null;
         var bmc:BitmapMovieClip = null;
         var largeScale:Number = NaN;
         var largeBounds:Rectangle = null;
         var largeBitmapData:Vector.<BitmapDataWrapper> = null;
         if(this.petIconType == PetIconType.RECTANGLE_OF_H5_RES)
         {
            bitmap = new Bitmap(this._rectangleBitmapData,"auto",true);
            bitmap.x = -bitmap.width / 2;
            bitmap.y = -bitmap.height / 2;
            rectangleIcon = new Sprite();
            rectangleIcon.addChild(bitmap);
            return rectangleIcon;
         }
         if(this._isSpine)
         {
            return SpineLoader.create(this._url);
         }
         if(this._domain.hasDefinition(this.className))
         {
            cls = this._domain.getDefinition(this.className) as Class;
         }
         else
         {
            cls = this._domain.getDefinition(this.defaultClassName) as Class;
         }
         rs = new cls() as DisplayObject;
         if(this._largeAsBitmap)
         {
            largeScale = 1;
            largeBounds = null;
            largeBitmapData = null;
            if(this.className.charAt(this.className.length - 1) == "L")
            {
               if(this._largeScale != null)
               {
                  if(this._largeScale is Number)
                  {
                     largeScale = this._largeScale as Number;
                  }
                  else
                  {
                     if(!(this._largeScale is Function))
                     {
                        throw new Error("Not support type of largeScale: " + typeof this._largeScale);
                     }
                     largeScale = (this._largeScale as Function).call(null,rs);
                  }
               }
               bmc = new BitmapMovieClip(true,this._largeBitmapSmoothing);
               if(this._largeBitmapDataCache != null)
               {
                  largeBitmapData = this._largeBitmapDataCache.getOrCreate(this.className,function():Vector.<BitmapDataWrapper>
                  {
                     return new Vector.<BitmapDataWrapper>((rs as MovieClip).totalFrames);
                  });
               }
               bmc.setBitmapDatasDynamic(largeBitmapData,rs,largeScale,this._largeBounds);
               rs = bmc;
            }
         }
         return rs;
      }
      
      private function addWaitMovie() : void
      {
         return;
         DisplayUtil.middleDisplay(this.waitMovie,this.width,this.height);
         if(this.petIconType == PetIconType.LARGE || this.petIconType == PetIconType.SMALL)
         {
            this.waitMovie.y -= 30;
         }
         this.addChild(this.waitMovie);
      }
      
      private function removeWaitMovie() : void
      {
         if(null != this.waitMovie)
         {
            DisplayUtil.stopAndRemove(this.waitMovie);
            this.waitMovie = null;
         }
      }
      
      private function icon2Bitmap(param1:DisplayObject) : DisplayObject
      {
         var _loc2_:DisplayObject = param1;
         var _loc3_:Number = 1.5;
         _loc2_.scaleX = _loc3_;
         _loc2_.scaleY = _loc3_;
         _loc2_ = DisplayUtil.cacheAsBitmap(_loc2_);
         var _loc4_:Sprite = new Sprite();
         _loc4_.addChild(_loc2_);
         _loc4_.scaleX = 1 / _loc3_;
         _loc4_.scaleY = 1 / _loc3_;
         return _loc4_;
      }
      
      private function fitFormation(param1:DisplayObject, param2:Number = 0, param3:Number = 0) : void
      {
         var _loc6_:Number = NaN;
         var _loc4_:Number = param2 / param1.width * param1.scaleX;
         var _loc5_:Number = param3 / param1.height * param1.scaleY;
         if(param2 > 0 && param3 > 0)
         {
            _loc6_ = _loc4_ > _loc5_ ? _loc4_ : _loc5_;
         }
         else if(param2 > 0)
         {
            _loc6_ = _loc4_;
         }
         else
         {
            if(param3 <= 0)
            {
               return;
            }
            _loc6_ = _loc5_;
         }
         param1.scaleX = _loc6_;
         param1.scaleY = _loc6_;
      }
      
      public function flipHorizontal(param1:* = -1) : void
      {
         if(!this.icon)
         {
            return;
         }
         this.icon.scaleX = param1;
      }
   }
}

