// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.chatbubble
{
   import com.fairygui.GComponent;
   import com.fairygui.GGraph;
   import com.fairygui.GImage;
   import com.fairygui.GObject;
   import com.fairygui.PackageItem;
   import com.fairygui.UIPackage;
   import flash.utils.ByteArray;
   import flash.utils.setTimeout;
   import mmo.material.chat.ChatMaterialAnimation;
   import mmo.material.chat.ChatMaterialAssetLoader;
   import mmo.material.chat.ChatMaterialRenderBase;
   
   internal final class ChatBubbleRender extends ChatMaterialRenderBase
   {
      
      private static var _packageUsers:Object = {};
      
      private static var _ownedPackages:Object = {};
      
      private var _skin:GObject;
      
      private var _fallback:GGraph;
      
      private var _candidates:Array;
      
      private var _request:Function;
      
      private var _lastError:Error;
      
      private var _icon:Boolean;
      
      private var _imageWaiters:Array = [];
      
      private var _imageGeneration:int;
      
      public function ChatBubbleRender(param1:Object, param2:Array, param3:Object = null)
      {
         super(param1,param3,60,40,true);
         this._candidates = param2.concat();
         this._icon = param3 != null && param3.icon === true;
         scope.add(this.clearImageWaiters);
         this._request = param3 == null ? null : param3.resourceRequest as Function;
         if(!this._icon)
         {
            this._fallback = new GGraph();
            this._fallback.touchable = false;
            this._fallback.drawRect(0,0,0,param3 != null && Boolean(param3.own) ? 16777215 : 15917999,1);
            surface.addChild(this._fallback);
         }
         this.layout();
         this.loadNext();
      }
      
      private static function retainPackage(param1:String) : Function
      {
         var alive:Boolean = false;
         var name:String = param1;
         _packageUsers[name] = int(_packageUsers[name]) + 1;
         alive = true;
         return function():void
         {
            if(!alive)
            {
               return;
            }
            alive = false;
            _packageUsers[name] = int(_packageUsers[name]) - 1;
            if(int(_packageUsers[name]) != 0)
            {
               return;
            }
            setTimeout(function():void
            {
               if(int(_packageUsers[name]) != 0)
               {
                  return;
               }
               var _loc1_:* = _ownedPackages[name] as UIPackage;
               delete _packageUsers[name];
               delete _ownedPackages[name];
               if(_loc1_ != null && UIPackage.getByName(name) === _loc1_)
               {
                  UIPackage.removePackage(name);
               }
            },0);
         };
      }
      
      private function loadNext() : void
      {
         var id:int;
         var ready:Function;
         var create:Function;
         var name:String = null;
         var key:String = null;
         var objectName:String = null;
         if(disposed)
         {
            return;
         }
         this.clearImageWaiters();
         if(this._skin != null)
         {
            ChatMaterialAnimation.setFairyActive(this._skin,false);
            this._skin.dispose();
            this._skin = null;
         }
         if(this._fallback != null)
         {
            this._fallback.visible = true;
         }
         if(this._candidates.length == 0)
         {
            renderFailed(this._lastError == null ? new Error("聊天框没有可用的正式美术") : this._lastError);
            return;
         }
         id = int(this._candidates.shift());
         name = "chatbubble/bubble" + id + "/bubbleres";
         key = name + ".fui";
         ready = function(param1:String):void
         {
            var skin:GObject = null;
            var url:String = param1;
            if(disposed)
            {
               return;
            }
            try
            {
               skin = UIPackage.createObjectFromURL(url);
               if(skin == null)
               {
                  throw new Error("聊天框组件不存在：" + key);
               }
               skin.touchable = false;
               _skin = skin;
               surface.addChildAt(_skin,0);
               if(_fallback != null)
               {
                  _fallback.visible = false;
               }
               layout();
               updateAnimation();
               if(_icon)
               {
                  waitForImages();
               }
               else
               {
                  renderReady();
               }
            }
            catch(error:Error)
            {
               if(skin != null)
               {
                  skin.dispose();
               }
               _skin = null;
               _lastError = error;
               loadNext();
            }
         };
         scope.add(retainPackage(name));
         objectName = "Bubble";
         create = function():void
         {
            var _loc1_:String = UIPackage.getItemURL(name,objectName);
            if(_loc1_ == null || _loc1_ == "")
            {
               throw new Error("聊天框缺少 " + objectName + "：" + key);
            }
            ready(_loc1_);
         };
         if(UIPackage.getByName(name) != null)
         {
            try
            {
               create();
            }
            catch(error:Error)
            {
               _lastError = error;
               loadNext();
            }
            return;
         }
         scope.add(ChatMaterialAssetLoader.load(key,function(param1:ByteArray):void
         {
            if(disposed)
            {
               return;
            }
            if(UIPackage.getByName(name) == null)
            {
               _ownedPackages[name] = UIPackage.addPackage(name,param1,null);
            }
            create();
         },function(param1:Error):void
         {
            _lastError = param1;
            loadNext();
         },this._request));
      }
      
      private function waitForImages() : void
      {
         var ready:Function;
         var images:Array = null;
         var generation:int = 0;
         var remaining:int = 0;
         var item:PackageItem = null;
         images = [];
         var pending:Array = [];
         this.collectImages(this._skin,images,pending);
         if(pending.length == 0)
         {
            this.finishImages(images);
            return;
         }
         generation = this._imageGeneration;
         remaining = int(pending.length);
         ready = function(param1:PackageItem):void
         {
            if(disposed || generation != _imageGeneration)
            {
               return;
            }
            if(param1.image == null)
            {
               _lastError = new Error("聊天框图片解码失败：" + param1.name);
               loadNext();
               return;
            }
            --remaining;
            if(remaining == 0)
            {
               clearImageWaiters();
               finishImages(images);
            }
         };
         for each(item in pending)
         {
            if(disposed || generation != this._imageGeneration)
            {
               return;
            }
            this._imageWaiters.push({
               "item":item,
               "callback":ready
            });
            item.owner.addItemCallback(item,ready);
         }
      }
      
      private function collectImages(param1:GObject, param2:Array, param3:Array) : void
      {
         var _loc6_:PackageItem = null;
         var _loc7_:int = 0;
         var _loc4_:GImage = param1 as GImage;
         if(_loc4_ != null)
         {
            param2.push(_loc4_);
            _loc6_ = _loc4_.packageItem;
            if(_loc6_ != null)
            {
               _loc6_ = _loc6_.getBranch().getHighResolution();
               if(!_loc6_.loaded && param3.indexOf(_loc6_) < 0)
               {
                  param3.push(_loc6_);
               }
               else if(Boolean(_loc6_.loaded) && _loc6_.image == null)
               {
                  throw new Error("聊天框图片解码失败：" + _loc6_.name);
               }
            }
            return;
         }
         var _loc5_:GComponent = param1 as GComponent;
         if(_loc5_ != null)
         {
            _loc7_ = 0;
            while(_loc7_ < _loc5_.numChildren)
            {
               this.collectImages(_loc5_.getChildAt(_loc7_),param2,param3);
               _loc7_++;
            }
         }
      }
      
      private function finishImages(param1:Array) : void
      {
         var _loc2_:GImage = null;
         if(disposed)
         {
            return;
         }
         for each(_loc2_ in param1)
         {
            if(_loc2_.texture == null)
            {
               this._lastError = new Error("聊天框图片不可用");
               this.loadNext();
               return;
            }
         }
         renderReady();
      }
      
      private function clearImageWaiters() : void
      {
         var _loc2_:Object = null;
         var _loc3_:PackageItem = null;
         ++this._imageGeneration;
         var _loc1_:Array = this._imageWaiters;
         this._imageWaiters = [];
         for each(_loc2_ in _loc1_)
         {
            _loc3_ = _loc2_.item as PackageItem;
            _loc3_.owner.removeItemCallback(_loc3_,_loc2_.callback);
         }
      }
      
      override protected function layout() : void
      {
         if(this._fallback != null)
         {
            this._fallback.setSize(surface.width,surface.height);
         }
         if(this._skin != null)
         {
            this._skin.setSize(surface.width,surface.height);
         }
      }
      
      override protected function updateAnimation() : void
      {
         if(this._skin != null)
         {
            ChatMaterialAnimation.setFairyActive(this._skin,active);
         }
      }
      
      override public function dispose() : void
      {
         if(disposed)
         {
            return;
         }
         if(this._skin != null)
         {
            ChatMaterialAnimation.setFairyActive(this._skin,false);
         }
         super.dispose();
         this._skin = null;
         this._fallback = null;
         this._candidates = [];
         this._request = null;
      }
   }
}

