// LATER: decompiled from the live material_avatarservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.avatar
{
   import com.adobe.utils.StringUtil;
   import com.greensock.events.LoaderEvent;
   import com.greensock.loading.ImageLoader;
   import com.greensock.loading.display.ContentDisplay;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObjectContainer;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.geom.Matrix;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.utils.Dictionary;
   import mmo.avatar.icon.ClothesIconManager;
   import mmo.avatar.proxy.AlbumAvatarProxy;
   import mmo.avatar.proxy.SceneAvatarProxy;
   import mmo.avatar.skin.AvatarRenderManager;
   import mmo.common.DisplayUtil;
   import mmo.common.EventBinder;
   import mmo.common.EventUtil;
   import mmo.common.dialog.NewDialog;
   import mmo.common.user.UserInfo;
   import mmo.common.utils.panel.PanelEvent;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.avatar.AvatarEvent;
   import mmo.interfaces.avatar.IAlbumAvatarProxy;
   import mmo.interfaces.avatar.IAvatarService;
   import mmo.interfaces.avatar.ISceneAvatarProxy;
   import mmo.interfaces.headiconborder.IHeadIconBorderService;
   import mmo.interfaces.material.clothes.AvatarInfo;
   import mmo.interfaces.material.clothes.Clothes;
   import mmo.interfaces.material.clothes.ClothesModelType;
   import mmo.interfaces.material.clothes.ClothesParts;
   import mmo.interfaces.material.clothes.ClothesSuit;
   import mmo.interfaces.material.clothes.IClothesService;
   import mmo.interfaces.user.IUserNameManager;
   
   public class AvatarService extends EventDispatcher implements IAvatarService
   {
      
      public static var mergeAvatar:Boolean = false;
      
      public static var frameViewCount:int = 0;
      
      public static var defaultClothIds:Vector.<int> = new Vector.<int>();
      
      public static const UPDATE_ADDITIONAL_CLOTHES:String = "3_0_4";
      
      public static const NORMAL_AVATAR_WIDTH:int = 100;
      
      private var tempClothes:String = "";
      
      private var _clothes:String = "";
      
      private var clothesService:IClothesService;
      
      public function AvatarService()
      {
         var _loc3_:String = null;
         super();
         this.clothesService = ServiceContainer.getService(IClothesService);
         mergeAvatar = false;
         frameViewCount = 35;
         var _loc1_:String = "1,10145";
         var _loc2_:Array = _loc1_.split(",");
         for each(_loc3_ in _loc2_)
         {
            defaultClothIds.push(new int(_loc3_));
         }
         AvatarRenderManager.instance.init();
      }
      
      public function getSceneAvatarProxy(param1:Dictionary = null) : ISceneAvatarProxy
      {
         return new SceneAvatarProxy(param1);
      }
      
      public function getAlbumAvatarProxy(param1:Boolean = false) : IAlbumAvatarProxy
      {
         return new AlbumAvatarProxy(param1);
      }
      
      public function setAdditionalClothes(param1:String) : void
      {
         this.tempClothes = param1;
         SocketClient.instance.addEventListener(UPDATE_ADDITIONAL_CLOTHES,this.onUpdatedAdditionalClothes);
         AvatarClient.getInstance().setAddtionalClothes(param1);
      }
      
      public function clearAdditionalClothes(param1:String) : void
      {
         AvatarClient.getInstance().clearAddtionalClothes(param1);
      }
      
      public function setAdditionalRidePetClothes(param1:String, param2:int) : void
      {
         SocketClient.instance.addEventListener(UPDATE_ADDITIONAL_CLOTHES,this.onUpdatedAdditionalClothes);
         AvatarClient.getInstance().setRidePetAddtionalClothes(param1,param2);
      }
      
      public function getClothesIcon(param1:int, param2:int = -1, param3:int = -1, param4:Function = null) : Sprite
      {
         return ClothesIconManager.getInstance().getIcon(param1,param2,param3,param4);
      }
      
      private function onUpdatedAdditionalClothes(param1:SocketClientEvent) : void
      {
         SocketClient.instance.removeEventListener(UPDATE_ADDITIONAL_CLOTHES,this.onUpdatedAdditionalClothes);
         this._clothes = this.tempClothes;
         this.tempClothes = "";
         this.dispatchEvent(param1);
      }
      
      public function getHeadIcon(param1:String = null, param2:String = null, param3:int = 0, param4:Boolean = false, param5:Boolean = true, param6:Boolean = false, param7:Boolean = false, param8:int = -1) : Sprite
      {
         var avatarContainer:* = undefined;
         var username:String = param1;
         var nickName:String = param2;
         var width:int = param3;
         var replaceAsBitmap:Boolean = param4;
         var isFaceLeft:Boolean = param5;
         var trueBitmapSize:Boolean = param6;
         var useHeadIconBorder:Boolean = param7;
         var borderId:int = param8;
         avatarContainer = new Sprite();
         var clothesService:IClothesService = ServiceContainer.getService(IClothesService) as IClothesService;
         var nickNameManager:IUserNameManager = ServiceContainer.getService(IUserNameManager) as IUserNameManager;
         if(username == null && nickName == null || username == UserInfo.userName || nickName == nickNameManager.getNickName(UserInfo.userName))
         {
            this.getSp(avatarContainer,clothesService.getMyAvatarInfo(),width,true,replaceAsBitmap,isFaceLeft,true,trueBitmapSize,useHeadIconBorder,borderId,false);
         }
         else
         {
            clothesService.getOthersAvatarInfo(username == null ? "" : username,function(param1:AvatarInfo):void
            {
               getSp(avatarContainer,param1,width,false,replaceAsBitmap,isFaceLeft,true,trueBitmapSize,useHeadIconBorder,borderId,false);
            },nickName);
         }
         return avatarContainer;
      }
      
      public function getHeadIconByAvtarInfo(param1:AvatarInfo, param2:int = 0, param3:Boolean = false, param4:Boolean = true, param5:Boolean = false, param6:Boolean = false, param7:int = -1) : Sprite
      {
         var _loc8_:* = new Sprite();
         this.getSp(_loc8_,param1,param2,false,param3,param4,true,param5,param6,param7,false);
         return _loc8_;
      }
      
      private function getSp(param1:Sprite, param2:AvatarInfo, param3:int, param4:Boolean, param5:Boolean = false, param6:Boolean = true, param7:Boolean = true, param8:Boolean = false, param9:Boolean = false, param10:int = -1, param11:Boolean = true, param12:Function = null) : void
      {
         var albumAvaterProxy:IAlbumAvatarProxy = null;
         var eb:EventBinder = null;
         var onAvatarSpriteCompleted:Function = null;
         var avatarContainer:Sprite = param1;
         var avatarInfo:AvatarInfo = param2;
         var width:int = param3;
         var isMe:Boolean = param4;
         var replaceAsBitmap:Boolean = param5;
         var isFaceLeft:Boolean = param6;
         var isHalfAvatar:Boolean = param7;
         var trueBitmapSize:Boolean = param8;
         var useHeadIconBorder:Boolean = param9;
         var borderId:int = param10;
         var isEffectSuit:Boolean = param11;
         var completed:Function = param12;
         avatarContainer.visible = false;
         albumAvaterProxy = this.getAlbumAvatarProxy(false);
         eb = new EventBinder(null,null);
         if(avatarContainer.parent == null)
         {
            eb.bind(avatarContainer,Event.ADDED_TO_STAGE,function(param1:Event):*
            {
               var evt:Event = param1;
               eb.unBindAll();
               eb.bind(avatarContainer,Event.REMOVED_FROM_STAGE,function(param1:Event):*
               {
                  eb.unBindAll();
                  albumAvaterProxy.dispose();
                  DisplayUtil.stop(avatarContainer);
               });
            });
         }
         else
         {
            eb.bind(avatarContainer,Event.REMOVED_FROM_STAGE,function(param1:Event):*
            {
               eb.unBindAll();
               albumAvaterProxy.dispose();
               DisplayUtil.stop(avatarContainer);
            });
         }
         onAvatarSpriteCompleted = function(param1:AvatarEvent):void
         {
            var _loc3_:Number = NaN;
            var _loc4_:int = 0;
            var _loc5_:Rectangle = null;
            var _loc6_:BitmapData = null;
            var _loc7_:Matrix = null;
            var _loc8_:Rectangle = null;
            var _loc9_:Bitmap = null;
            var _loc10_:Sprite = null;
            var _loc11_:Point = null;
            var _loc12_:Sprite = null;
            var _loc13_:Rectangle = null;
            var _loc14_:Rectangle = null;
            albumAvaterProxy.removeEventListener(AvatarEvent.AVATAR_SPRITE_COMPLETED,onAvatarSpriteCompleted);
            var _loc2_:Sprite = albumAvaterProxy.getSprite();
            if(avatarContainer == null || _loc2_ == null)
            {
               return;
            }
            _loc2_.name = "Avatar";
            if(avatarInfo.getModelType() == ClothesModelType.POPULAR_MODEL)
            {
               _loc2_.y += 30;
            }
            if(isHalfAvatar && trueBitmapSize)
            {
               avatarContainer.addChildAt(_loc2_,0);
               DisplayUtil.toSpecialFrame(_loc2_,4);
               if(!isFaceLeft)
               {
                  _loc2_.scaleX = -_loc2_.scaleX;
               }
               if(width == 0)
               {
                  _loc3_ = 1;
                  _loc4_ = NORMAL_AVATAR_WIDTH;
               }
               else
               {
                  _loc3_ = width / NORMAL_AVATAR_WIDTH;
                  _loc4_ = width;
               }
               _loc5_ = _loc2_.getBounds(avatarContainer);
               _loc5_.x *= _loc3_;
               _loc5_.y *= _loc3_;
               _loc5_.width *= _loc3_;
               _loc5_.height *= _loc3_;
               _loc6_ = new BitmapData(_loc4_,_loc4_,true,0);
               _loc7_ = new Matrix();
               _loc7_.tx = 50 * _loc3_;
               _loc7_.ty = 200 * _loc3_;
               _loc7_.a = _loc7_.d = _loc3_;
               _loc8_ = new Rectangle(0,0,_loc4_,_loc4_);
               _loc6_.draw(avatarContainer,_loc7_,null,null,_loc8_);
               _loc9_ = new Bitmap(_loc6_);
               avatarContainer.removeChild(_loc2_);
               avatarContainer.addChildAt(_loc9_,0);
            }
            else
            {
               _loc10_ = new Sprite();
               _loc10_.addChildAt(_loc2_,0);
               if(isHalfAvatar)
               {
                  _loc2_.x = 50;
                  _loc2_.y = 200;
                  _loc11_ = _loc10_.localToGlobal(new Point(0,0));
                  _loc12_ = new Sprite();
                  _loc12_.graphics.beginFill(16711680);
                  _loc12_.graphics.drawRect(0,0,100,100);
                  _loc12_.graphics.endFill();
                  _loc10_.addChild(_loc12_);
                  _loc10_.mask = _loc12_;
                  if(width != 0)
                  {
                     _loc10_.scaleX = _loc10_.scaleY = width / NORMAL_AVATAR_WIDTH;
                  }
               }
               else if(trueBitmapSize && width != 0)
               {
                  DisplayUtil.toSpecialFrame(_loc2_);
                  _loc13_ = DisplayUtil.getVisibleBounds(_loc2_);
                  _loc14_ = _loc2_.getBounds(_loc10_);
                  _loc2_.scaleX = _loc2_.scaleY = Math.min(width / _loc13_.width,width / _loc13_.height);
                  _loc2_.x = width / 2 - (_loc13_.width / 2 + _loc14_.x + _loc13_.x) * _loc2_.scaleX;
                  _loc2_.y = width / 2 - (_loc13_.height / 2 + _loc14_.y + _loc13_.y) * _loc2_.scaleY;
               }
               if(!isFaceLeft)
               {
                  _loc2_.scaleX = -_loc2_.scaleX;
               }
               if(replaceAsBitmap)
               {
                  DisplayUtil.replaceAsBitmap(_loc2_,true);
               }
               avatarContainer.scaleX = avatarContainer.scaleY = 1;
               avatarContainer.addChild(_loc10_);
            }
            avatarContainer.visible = true;
            if(useHeadIconBorder)
            {
               addHeadIconBorder(avatarContainer,avatarInfo,width * 1.2,borderId);
            }
            if(completed != null)
            {
               completed();
            }
         };
         albumAvaterProxy.addEventListener(AvatarEvent.AVATAR_SPRITE_COMPLETED,onAvatarSpriteCompleted);
         albumAvaterProxy.setAvatarInfo(avatarInfo,isEffectSuit);
      }
      
      public function addHeadIconBorder(param1:DisplayObjectContainer, param2:AvatarInfo, param3:Number = 0, param4:int = -1) : void
      {
         var container:DisplayObjectContainer = param1;
         var avatarInfo:AvatarInfo = param2;
         var width:Number = param3;
         var borderId:int = param4;
         if(borderId == 0)
         {
            return;
         }
         ServiceContainer.tryGetService(IHeadIconBorderService,function(param1:IHeadIconBorderService, param2:Object):void
         {
            var _loc4_:Sprite = null;
            var _loc3_:int = borderId;
            if(_loc3_ == -1)
            {
               _loc3_ = int(param1.getBorderIdByInfo(avatarInfo));
            }
            if(_loc3_ != 0)
            {
               if(width == 0)
               {
                  width = NORMAL_AVATAR_WIDTH;
               }
               _loc4_ = param1.getView(_loc3_,width,width);
               container.addChild(_loc4_);
            }
         });
      }
      
      public function get additionalClothes() : String
      {
         return this._clothes;
      }
      
      public function getHalfAvatar(param1:Number, param2:Number, param3:AvatarInfo = null, param4:Boolean = false, param5:Boolean = true, param6:Boolean = false, param7:Boolean = true, param8:Function = null) : Sprite
      {
         var _loc9_:IAlbumAvatarProxy = this.getAlbumAvatarProxy(false);
         param3 = param3 == null ? this.clothesService.getMyAvatarInfo() : param3;
         var _loc10_:Sprite = new Sprite();
         this.getSp(_loc10_,param3,param1 > param2 ? int(param1) : int(param2),false,param4,param5,true,param6,false,-1,param7,param8);
         return _loc10_;
      }
      
      public function getFullAvatar(param1:Number = 100, param2:Number = 100, param3:AvatarInfo = null, param4:Boolean = false, param5:Boolean = true, param6:Boolean = true, param7:Function = null) : Sprite
      {
         var _loc8_:IAlbumAvatarProxy = this.getAlbumAvatarProxy(false);
         param3 = param3 == null ? this.clothesService.getMyAvatarInfo() : param3;
         var _loc9_:Sprite = new Sprite();
         _loc9_.name = "AvatarWrapper";
         this.getSp(_loc9_,param3,param1 > param2 ? int(param1) : int(param2),false,param4,param5,false,false,false,-1,param6,param7);
         return _loc9_;
      }
      
      public function getBatchQQIconUrl(param1:Array, param2:Function) : void
      {
         var userNames:Array = param1;
         var callBack:Function = param2;
         var CMD:String = "17_14";
         EventUtil.addEventListenerOnce(SocketClient.instance,CMD,function(param1:SocketClientEvent):void
         {
            if(callBack != null)
            {
               callBack.apply(null,[param1.params["as"]]);
            }
         });
         SocketClient.instance.sendXtMessage("UserDisplayExtension",CMD,{"uns":userNames});
      }
      
      public function loadQQIconByUrl(param1:String, param2:Sprite, param3:Number = 0, param4:Number = 0, param5:Number = 0, param6:Number = 0) : void
      {
         var imageLoader:ImageLoader;
         var onComplete:Function = null;
         var url:String = param1;
         var container:Sprite = param2;
         var width:Number = param3;
         var height:Number = param4;
         var x:Number = param5;
         var y:Number = param6;
         onComplete = function(param1:LoaderEvent):void
         {
            var contentDisplay:ContentDisplay = null;
            var isPrintScreen:Boolean = false;
            var onBeforePrintScreen:Function = null;
            var onAfterPrintScreen:Function = null;
            var onContentDisplayRemoved:Function = null;
            var evt:LoaderEvent = param1;
            contentDisplay = evt.target.content;
            onBeforePrintScreen = function(param1:PanelEvent):void
            {
               isPrintScreen = true;
               if(contentDisplay.parent == container)
               {
                  container.removeChild(contentDisplay);
               }
            };
            onAfterPrintScreen = function(param1:PanelEvent):void
            {
               container.addChild(contentDisplay);
            };
            onContentDisplayRemoved = function(param1:Event):void
            {
               if(!isPrintScreen)
               {
                  contentDisplay.removeEventListener(Event.REMOVED_FROM_STAGE,onContentDisplayRemoved);
                  ModalDialogManager.getInstance().removeEventListener(PanelEvent.BEFORE_PRINT_SCREEN,onBeforePrintScreen);
                  ModalDialogManager.getInstance().removeEventListener(PanelEvent.AFTER_PRINT_SCREEN,onAfterPrintScreen);
               }
            };
            var onContentDisplayAdded:Function = function(param1:Event):void
            {
               if(!isPrintScreen)
               {
                  contentDisplay.addEventListener(Event.REMOVED_FROM_STAGE,onContentDisplayRemoved);
                  ModalDialogManager.getInstance().addEventListener(PanelEvent.BEFORE_PRINT_SCREEN,onBeforePrintScreen);
                  ModalDialogManager.getInstance().addEventListener(PanelEvent.AFTER_PRINT_SCREEN,onAfterPrintScreen);
               }
               else
               {
                  isPrintScreen = false;
               }
            };
            contentDisplay.addEventListener(Event.ADDED_TO_STAGE,onContentDisplayAdded);
            if(width > 0)
            {
               contentDisplay.width = width;
            }
            if(height > 0)
            {
               contentDisplay.height = height;
            }
            container.addChild(contentDisplay);
         };
         if(StringUtil.isNullOrEmpty(url))
         {
            return;
         }
         imageLoader = new ImageLoader(url,{
            "x":x,
            "y":y,
            "onComplete":onComplete
         });
         imageLoader.autoDispose = true;
         imageLoader.load();
      }
      
      public function getSuitView(param1:int, param2:Array = null, param3:Number = 100, param4:Number = 100, param5:Boolean = false, param6:Boolean = true, param7:Boolean = false, param8:Boolean = false) : Sprite
      {
         var _loc17_:Array = null;
         var _loc18_:ClothesParts = null;
         var _loc19_:Boolean = false;
         var _loc9_:Sprite = new Sprite();
         _loc9_.name = "suitView_" + param1;
         var _loc10_:ClothesSuit = this.clothesService.getSuitDataById(param1);
         if(_loc10_ == null)
         {
            NewDialog.showFailMessage("套装不存在");
            return _loc9_;
         }
         var _loc11_:Array = [];
         var _loc12_:String = "";
         var _loc13_:int = 0;
         while(_loc13_ < _loc10_.clothesList.length)
         {
            _loc17_ = this.clothesService.getClothesDataById(_loc10_.clothesList[_loc13_]).parts;
            for each(_loc18_ in _loc17_)
            {
               _loc11_.push(_loc18_.clothesPos);
            }
            if(_loc12_ != "")
            {
               _loc12_ += ";";
            }
            _loc12_ += _loc10_.clothesList[_loc13_];
            _loc13_++;
         }
         var _loc14_:Array = [];
         var _loc15_:Array = [[6,7],[3211,3212,3213,3214,3215,3216]];
         _loc14_ = _loc15_[_loc10_.modelType];
         if(param2 != null)
         {
            _loc14_ = _loc14_.concat(param2);
         }
         _loc13_ = 0;
         while(_loc13_ < _loc14_.length)
         {
            _loc19_ = false;
            _loc17_ = this.clothesService.getClothesDataById(_loc14_[_loc13_]).parts;
            for each(_loc18_ in _loc17_)
            {
               if(_loc11_.indexOf(_loc18_.clothesPos) != -1)
               {
                  _loc19_ = true;
                  break;
               }
            }
            if(!_loc19_)
            {
               if(_loc12_ != "")
               {
                  _loc12_ += ";";
               }
               _loc12_ += _loc14_[_loc13_];
            }
            _loc13_++;
         }
         var _loc16_:AvatarInfo = new AvatarInfo();
         _loc16_.setModelType(_loc10_.modelType);
         _loc16_.setAvatarInfoWithString(_loc12_);
         this.getSp(_loc9_,_loc16_,param3,false,param5,param6,param7,param8);
         return _loc9_;
      }
      
      public function getMultiClothesView(param1:Array, param2:Array = null, param3:Number = 100, param4:Number = 100, param5:Boolean = false, param6:Boolean = true, param7:Boolean = false, param8:Boolean = false) : Sprite
      {
         var _loc18_:Clothes = null;
         var _loc19_:Array = null;
         var _loc20_:ClothesParts = null;
         var _loc21_:Boolean = false;
         var _loc9_:Sprite = new Sprite();
         if(param1 == null || param1.length <= 0)
         {
            NewDialog.showFailMessage("服装配置为空！");
            return _loc9_;
         }
         var _loc10_:Boolean = false;
         var _loc11_:Array = [];
         var _loc12_:String = "";
         var _loc13_:int = 0;
         while(_loc13_ < param1.length)
         {
            _loc18_ = this.clothesService.getClothesDataById(param1[_loc13_]);
            _loc10_ ||= _loc18_.modelType == ClothesModelType.POPULAR_MODEL;
            _loc19_ = _loc18_.parts;
            for each(_loc20_ in _loc19_)
            {
               _loc11_.push(_loc20_.clothesPos);
            }
            if(_loc12_ != "")
            {
               _loc12_ += ";";
            }
            _loc12_ += param1[_loc13_];
            _loc13_++;
         }
         var _loc14_:int = _loc10_ ? int(ClothesModelType.POPULAR_MODEL) : int(ClothesModelType.CLASSICAL_MODEL);
         var _loc15_:Array = [];
         var _loc16_:Array = [[6,7],[3211,3212,3213,3214,3215,3216]];
         _loc15_ = _loc16_[_loc14_];
         if(param2 != null)
         {
            _loc15_ = _loc15_.concat(param2);
         }
         _loc13_ = 0;
         while(_loc13_ < _loc15_.length)
         {
            _loc21_ = false;
            _loc19_ = this.clothesService.getClothesDataById(_loc15_[_loc13_]).parts;
            for each(_loc20_ in _loc19_)
            {
               if(_loc11_.indexOf(_loc20_.clothesPos) != -1)
               {
                  _loc21_ = true;
                  break;
               }
            }
            if(!_loc21_)
            {
               if(_loc12_ != "")
               {
                  _loc12_ += ";";
               }
               _loc12_ += _loc15_[_loc13_];
            }
            _loc13_++;
         }
         var _loc17_:AvatarInfo = new AvatarInfo();
         _loc17_.setModelType(_loc14_);
         _loc17_.setAvatarInfoWithString(_loc12_);
         this.getSp(_loc9_,_loc17_,param3,false,param5,param6,param7,param8);
         return _loc9_;
      }
   }
}

