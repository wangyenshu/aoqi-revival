// LATER: decompiled from the live material_avatarservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.avatar.skin
{
   import flash.display.Bitmap;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.events.IEventDispatcher;
   import flash.utils.Dictionary;
   import mmo.avatar.AvatarService;
   import mmo.avatar.cache.ClothPartBitmap;
   import mmo.avatar.cache.FrameData;
   import mmo.interfaces.IDispose;
   import mmo.interfaces.avatar.ActionInfo;
   import mmo.interfaces.avatar.SkinInfo;
   import mmo.interfaces.avatar.skininfo.SkinInfoFactory;
   import mmo.interfaces.material.clothes.ClothesParts;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;
   
   public class SkinProxy extends EventDispatcher implements IDispose, IEventDispatcher
   {
      
      private static const IgnoreTopParts:Array = [];
      
      private var _container:SkinProxyContainer;
      
      private var _clothesPartsData:ClothesParts;
      
      private var _partBitmap:ClothPartBitmap;
      
      private var _info:SkinInfo;
      
      private var _bitmap:Bitmap;
      
      private var _actionMap:Dictionary;
      
      private var _currentActionInfo:ActionInfo;
      
      private var _currentActionFrame:int;
      
      private var __currentCol:int;
      
      private var __currentFrameData:SkinProxyFrameData;
      
      private var _forbiddenAction:Dictionary;
      
      private var _haveRegist:Boolean = false;
      
      private var _disposed:Boolean = false;
      
      private var _ignoreTop:Boolean = false;
      
      private var _top:Number = 0;
      
      private var _no:String;
      
      private var _actionFrameListMap:Object = {};
      
      private var _frameList:Vector.<int>;
      
      public function SkinProxy(param1:Sprite, param2:ClothesParts, param3:ClothPartBitmap, param4:Dictionary)
      {
         super();
         this._container = param1 as SkinProxyContainer;
         this._clothesPartsData = param2;
         this._forbiddenAction = param4;
         this._no = this._clothesPartsData.clothesNo;
         this.init(param3);
         this.initAction();
         var _loc5_:String = this._clothesPartsData.clothesNo.substr(0,7);
         if(IgnoreTopParts.indexOf(_loc5_) != -1)
         {
            this._ignoreTop = true;
         }
         SceneManager.getInstance().addEventListener(SceneManagerEvent.SUSPEND_STATE_CHANGED,this.onSuspendChanged);
         this._container.addEventListener(SkinProxyContainer.onShow,this.onContianerShow);
      }
      
      private function init(param1:ClothPartBitmap) : void
      {
         this._info = param1.skinInfo;
         if(this._info == null)
         {
            this._info = this._clothesPartsData.skinInfo;
         }
         else
         {
            this._info.actionInfo;
         }
         if(this._info == null)
         {
            this._info = SkinInfoFactory.CLOTHES;
         }
         this._partBitmap = param1;
      }
      
      private function initAction() : void
      {
         var _loc3_:ActionInfo = null;
         this._bitmap = new Bitmap();
         this._bitmap.name = this._clothesPartsData.clothesNo;
         this._actionMap = new Dictionary();
         var _loc1_:int = 0;
         var _loc2_:int = int(this._info.actionInfo.length);
         while(_loc1_ < _loc2_)
         {
            _loc3_ = this._info.actionInfo[_loc1_];
            this._actionMap[_loc3_.action] = _loc3_;
            _loc1_++;
         }
      }
      
      public function get displayObject() : DisplayObject
      {
         return this._bitmap;
      }
      
      public function get skinInfo() : SkinInfo
      {
         return this._info;
      }
      
      public function get clothesPartsData() : ClothesParts
      {
         return this._clothesPartsData;
      }
      
      public function get forbiddenAction() : Dictionary
      {
         return this._forbiddenAction;
      }
      
      public function setSmoothing() : void
      {
         this._bitmap.smoothing = true;
      }
      
      public function action(param1:String) : Boolean
      {
         if(this._info.action(this._container,param1) != null)
         {
            this.stopActionFrame();
            return true;
         }
         var _loc2_:ActionInfo = this._actionMap[param1];
         if(_loc2_ == null)
         {
            this.stopActionFrame();
            return false;
         }
         if(this._forbiddenAction != null && this._forbiddenAction.hasOwnProperty(_loc2_.action))
         {
            return false;
         }
         this._currentActionInfo = _loc2_;
         this._currentActionFrame = 0;
         this._currentCol = -1;
         this.ressetFrameList();
         this._actionFrameListMap[this._currentActionInfo.action] = this._frameList;
         if(!AvatarService.mergeAvatar)
         {
            if(this._frameList.length > 1)
            {
               this.addEnterFrame();
            }
            else
            {
               this.removeEnterFrame();
            }
         }
         this.refreshAction();
         return false;
      }
      
      private function stopActionFrame() : void
      {
         this._frameList = new Vector.<int>();
         this.removeEnterFrame();
         this.clearBitmap();
      }
      
      private function addEnterFrame() : void
      {
         if(this._haveRegist)
         {
            return;
         }
         AvatarRenderManager.instance.register(this.onEnterFrame);
         this._haveRegist = true;
      }
      
      private function removeEnterFrame() : void
      {
         AvatarRenderManager.instance.remove(this.onEnterFrame);
         this._haveRegist = false;
      }
      
      private function onContainerFrame(param1:Event) : void
      {
         this.onEnterFrame();
      }
      
      private function ressetFrameList() : void
      {
         var _loc3_:int = 0;
         if(this._actionFrameListMap.hasOwnProperty(this._currentActionInfo.action))
         {
            this._frameList = this._actionFrameListMap[this._currentActionInfo.action];
            return;
         }
         this._frameList = new Vector.<int>();
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         if(Boolean(this._currentActionInfo.isStandMovie) && this._clothesPartsData.standMovie != "")
         {
            _loc1_ = 0;
            while(_loc1_ < this._clothesPartsData.standMovie.length)
            {
               _loc2_ = new int(this._clothesPartsData.standMovie.substr(_loc1_,1));
               this._frameList.push(_loc2_);
               _loc1_++;
            }
            return;
         }
         if(this._currentActionInfo.length == 1)
         {
            this._frameList.push(0);
         }
         else
         {
            _loc1_ = 0;
            while(_loc1_ < this._currentActionInfo.length)
            {
               _loc3_ = 0;
               while(_loc3_ <= this._currentActionInfo.delay)
               {
                  this._frameList.push(_loc1_);
                  _loc3_++;
               }
               _loc1_++;
            }
         }
      }
      
      private function clearBitmap() : void
      {
         this._bitmap.bitmapData = null;
      }
      
      private function onEnterFrame() : void
      {
         if(this._disposed || !this._haveRegist)
         {
            return;
         }
         this.refreshAction();
      }
      
      private function refreshAction() : void
      {
         if(Boolean(SceneManager.getInstance().isSuspend) || this._container.isSuspend)
         {
            return;
         }
         var _loc1_:* = this.getNextCol();
         if(this._currentCol == _loc1_)
         {
            return;
         }
         this._currentCol = _loc1_;
         var _loc2_:FrameData = this.getFrameDataFromPart(this._currentActionInfo.row,this._currentCol,this._currentActionInfo.rotate);
         if(_loc2_ != null && _loc2_.bitmapData != null)
         {
            if(this._bitmap.bitmapData != _loc2_.bitmapData)
            {
               this._bitmap.bitmapData = _loc2_.bitmapData;
            }
            if(this._bitmap.x != _loc2_.rect.x)
            {
               this._bitmap.x = _loc2_.rect.x;
            }
            if(this._bitmap.y != _loc2_.rect.y)
            {
               this._bitmap.y = _loc2_.rect.y;
               if(!this._ignoreTop || this._top == 0)
               {
                  this._top = this._bitmap.y;
               }
            }
            if(this._bitmap.scaleX != _loc2_.scaleX)
            {
               this._bitmap.scaleX = _loc2_.scaleX;
            }
         }
         else
         {
            this.clearBitmap();
            this._top = 0;
         }
         this.dispatchEvent(new SkinProxyEvent(SkinProxyEvent.onRender,this._top,this._currentActionInfo.action));
      }
      
      public function getFrameData() : SkinProxyFrameData
      {
         var _loc1_:* = this.getNextCol();
         if(this._currentCol == _loc1_ && this._currentFrameData != null)
         {
            return this._currentFrameData;
         }
         this._currentCol = _loc1_;
         var _loc2_:FrameData = this.getFrameDataFromPart(this._currentActionInfo.row,this._currentCol,0);
         var _loc3_:int = this._currentActionInfo.rotate == 0 ? 1 : -1;
         this._currentFrameData = new SkinProxyFrameData(_loc2_,_loc3_);
         return this._currentFrameData;
      }
      
      private function getNextCol() : int
      {
         var _loc3_:* = undefined;
         if(this._frameList.length == 1)
         {
            return this._frameList[0];
         }
         var _loc1_:int = this._frameList[this._currentActionFrame];
         var _loc2_:int = this._partBitmap.getColCount(this._currentActionInfo.row);
         if(_loc1_ >= _loc2_)
         {
            _loc1_ = _loc2_ - 1;
         }
         ++this._currentActionFrame;
         if(this._currentActionFrame >= this._frameList.length)
         {
            _loc3_ = this._currentActionInfo.repeatStartCol * (this._currentActionInfo.delay + 1);
            if(_loc3_ >= this._frameList.length)
            {
               _loc3_ = this._frameList.length - 1;
            }
            this._currentActionFrame = _loc3_;
         }
         return _loc1_;
      }
      
      private function getFrameDataFromPart(param1:int, param2:int, param3:int) : FrameData
      {
         var _loc4_:FrameData = this._partBitmap.getFrameCache(param1,param2);
         if(_loc4_ == null || param3 == 0)
         {
            return _loc4_;
         }
         return _loc4_.getRoateData();
      }
      
      private function onSuspendChanged(param1:SceneManagerEvent) : void
      {
         this.resume();
      }
      
      private function onContianerShow(param1:Event) : void
      {
         this.resume();
      }
      
      private function resume() : void
      {
         if(this._disposed || this._frameList == null || this._frameList.length == 0)
         {
            return;
         }
         if(!SceneManager.getInstance().isSuspend && !this._container.isSuspend)
         {
            this.refreshAction();
         }
      }
      
      private function get _currentCol() : int
      {
         return this.__currentCol;
      }
      
      private function set _currentCol(param1:int) : void
      {
         this.__currentCol = param1;
      }
      
      public function dispose() : void
      {
         if(this._disposed)
         {
            return;
         }
         SceneManager.getInstance().removeEventListener(SceneManagerEvent.SUSPEND_STATE_CHANGED,this.onSuspendChanged);
         AvatarRenderManager.instance.remove(this.onEnterFrame);
         this._haveRegist = false;
         this._container.removeEventListener(SkinProxyContainer.onShow,this.onContianerShow);
         this._container = null;
         this._disposed = true;
         this._clothesPartsData = null;
         if(this._bitmap != null)
         {
            this.clearBitmap();
            this._bitmap = null;
         }
         this._partBitmap = null;
         this._actionMap = null;
         this._currentActionInfo = null;
         this._forbiddenAction = null;
         this._actionMap = null;
         this._info = null;
      }
      
      public function get _currentFrameData() : SkinProxyFrameData
      {
         return this.__currentFrameData;
      }
      
      public function set _currentFrameData(param1:SkinProxyFrameData) : void
      {
         this.__currentFrameData = param1;
      }
   }
}

