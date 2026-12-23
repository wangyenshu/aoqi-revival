// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.chatbubble
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.system.ApplicationDomain;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.changeable.ChangeableCollectionEvent;
   import mmo.interfaces.material.AbstractMaterialService;
   import mmo.interfaces.material.IGetMaterialDataService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.chat.ChatMaterialEvent;
   import mmo.interfaces.material.chat.ChatUserMaterial;
   import mmo.interfaces.material.chat.IChatMaterialRender;
   import mmo.interfaces.material.chatbubble.ChatBubble;
   import mmo.interfaces.material.chatbubble.ChatBubbleTypes;
   import mmo.interfaces.material.chatbubble.IChatBubbleService;
   import mmo.interfaces.material.item.IItemService;
   import mmo.material.chatbubble.identity.ChatBubbleIdentityFactory;
   import mmo.material.chatbubble.identity.IChatBubbleIdentity;
   
   public class ChatBubbleService extends AbstractMaterialService implements IChatBubbleService
   {
      
      private var _definitions:Array = [];
      
      private var _defaultId:int = -1;
      
      private var _configured:Boolean = false;
      
      private var _initialized:Boolean = false;
      
      private var _pendingInventory:Array = [];
      
      private var _items:IItemService;
      
      private var _requestingItems:Boolean = false;
      
      private var _unknownDefinitions:Object = {};
      
      public function ChatBubbleService()
      {
         super();
         addEventListener(ChangeableCollectionEvent.onObjectPropertyChanged,this.onInventoryChanged);
      }
      
      private function configure(param1:Array, param2:int) : void
      {
         var _loc4_:ChatBubble = null;
         var _loc5_:ChatBubble = null;
         var _loc6_:UserMaterial = null;
         if(this._configured)
         {
            throw new Error("ChatBubble 配置已安装，换号请重建服务");
         }
         if(param1 == null)
         {
            throw new ArgumentError("ChatBubble 配置为空");
         }
         var _loc3_:Object = {};
         for each(_loc4_ in param1)
         {
            if(_loc4_ == null || _loc4_.id <= 0 || _loc3_[_loc4_.id] != null)
            {
               throw new ArgumentError("ChatBubble 编号无效或重复");
            }
            _loc3_[_loc4_.id] = _loc4_;
         }
         _loc5_ = _loc3_[param2] as ChatBubble;
         if(_loc5_ == null || !_loc5_.playerVisible || _loc5_.conditionType != ChatBubbleTypes.MATERIAL && _loc5_.conditionType != ChatBubbleTypes.DEFAULT)
         {
            throw new ArgumentError("需配置无身份条件、玩家可见的默认聊天框");
         }
         materialsMap = _loc3_;
         this._definitions = param1.concat();
         this._defaultId = param2;
         this._configured = true;
         for each(_loc6_ in getObjects())
         {
            if(_loc6_ is ChatUserMaterial && _loc3_[_loc6_.materialId] != null)
            {
               ChatUserMaterial(_loc6_).bindDefinition(_loc3_[_loc6_.materialId]);
            }
         }
         this.loadInventory();
         this.connectItems();
         dispatchEvent(new Event(Event.CHANGE));
      }
      
      override public function init() : void
      {
         var _loc3_:Array = null;
         var _loc4_:ChatBubble = null;
         if(this._initialized)
         {
            return;
         }
         var _loc1_:IGetMaterialDataService = ServiceContainer.getService(IGetMaterialDataService);
         var _loc2_:Array = _loc1_.getMaterialData(this.materialType) as Array;
         this._pendingInventory = _loc2_ == null ? [] : _loc2_.concat();
         if(!this._configured)
         {
            _loc3_ = [];
            for each(_loc4_ in ChatBubbleData.DATA)
            {
               _loc3_.push(_loc4_);
            }
            _loc3_.sortOn("id",Array.NUMERIC);
            this.configure(_loc3_,ChatBubbleData.DEFAULT_ID);
         }
         else
         {
            this.loadInventory();
         }
         this._initialized = true;
         onInited();
         this.connectItems();
      }
      
      private function loadInventory() : void
      {
         var _loc1_:Object = null;
         var _loc2_:UserMaterial = null;
         if(!this._configured)
         {
            return;
         }
         for each(_loc1_ in this._pendingInventory)
         {
            _loc2_ = getMyMaterialById(int(_loc1_.i));
            if(_loc2_ == null)
            {
               addMyMaterial(this.getNewUserMaterial(int(_loc1_.i),int(_loc1_.n),int(_loc1_.uq)));
            }
            else
            {
               _loc2_.setQuantity(int(_loc1_.n));
               _loc2_.setValue(UserMaterial.propertyUseUp,int(_loc1_.uq));
            }
         }
         this._pendingInventory = [];
      }
      
      private function createUnknownDefinition(param1:int) : ChatBubble
      {
         return new ChatBubble(param1,"","","","",0,ChatBubbleTypes.MATERIAL,"",false,"","","");
      }
      
      override public function get materialType() : int
      {
         return MaterialTypes.CHAT_BUBBLE;
      }
      
      override public function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial
      {
         var _loc4_:ChatBubble = this.getMaterialById(param1) as ChatBubble;
         if(_loc4_ == null)
         {
            _loc4_ = this.createUnknownDefinition(param1);
            this._unknownDefinitions[param1] = _loc4_;
         }
         return new ChatUserMaterial(_loc4_,this.materialType,param2,param3);
      }
      
      override public function getMaterialById(param1:int) : Material
      {
         var _loc2_:ChatBubble = null;
         if(materialsMap[param1] != null)
         {
            return materialsMap[param1];
         }
         if(param1 <= 0)
         {
            return null;
         }
         if(this._unknownDefinitions[param1] == null)
         {
            _loc2_ = this.createUnknownDefinition(param1);
            this._unknownDefinitions[param1] = _loc2_;
         }
         return this._unknownDefinitions[param1];
      }
      
      public function get defaultBubbleId() : int
      {
         return this._defaultId;
      }
      
      public function renderBubble(param1:Object, param2:int, param3:ApplicationDomain = null, param4:Object = null) : IChatMaterialRender
      {
         var _loc9_:ChatBubble = null;
         var _loc5_:Boolean = param4 != null && Boolean(param4.own);
         var _loc6_:ChatBubble = this.renderDefinition(param2);
         var _loc7_:Array = [];
         var _loc8_:Object = {};
         this.addRenderCandidate(_loc7_,_loc8_,_loc6_,_loc5_);
         if(param4 == null || param4.icon !== true)
         {
            _loc9_ = this.renderDefinition(this._configured ? this._defaultId : ChatBubbleData.DEFAULT_ID);
            this.addRenderCandidate(_loc7_,_loc8_,_loc9_,_loc5_);
            this.addRenderCandidate(_loc7_,_loc8_,_loc9_,false);
            if(_loc7_.length == 0)
            {
               _loc7_.push(ChatBubbleData.DEFAULT_ID);
            }
         }
         return new ChatBubbleRender(param1,_loc7_,param4);
      }
      
      private function renderDefinition(param1:int) : ChatBubble
      {
         return this._configured ? this.getBubbleById(param1) : ChatBubbleData.DATA[param1] as ChatBubble;
      }
      
      private function addRenderCandidate(param1:Array, param2:Object, param3:ChatBubble, param4:Boolean) : void
      {
         var _loc5_:ChatBubble = null;
         if(param3 == null)
         {
            return;
         }
         if(param4 && param3.ownBubbleId > 0)
         {
            _loc5_ = this.renderDefinition(param3.ownBubbleId);
            if(_loc5_ != null)
            {
               param3 = _loc5_;
            }
         }
         if(Boolean(param2[param3.id]))
         {
            return;
         }
         param2[param3.id] = true;
         param1.push(param3.id);
      }
      
      public function getBubbleById(param1:int) : ChatBubble
      {
         return materialsMap[param1] as ChatBubble;
      }
      
      public function getAllBubbles(param1:Boolean = false) : Array
      {
         var _loc3_:ChatBubble = null;
         var _loc2_:Array = [];
         for each(_loc3_ in this._definitions)
         {
            if(param1 || Boolean(_loc3_.playerVisible))
            {
               _loc2_.push(_loc3_);
            }
         }
         return _loc2_;
      }
      
      private function notifyInventoryChanged() : void
      {
         dispatchEvent(new ChatMaterialEvent());
      }
      
      public function getConditionItemQuantity(param1:int) : Number
      {
         var _loc2_:ChatBubble = this.getBubbleById(param1);
         return _loc2_ != null && _loc2_.conditionType == ChatBubbleTypes.ITEM_IDENTITY ? this.itemQuantity(_loc2_.conditionItemId) : 0;
      }
      
      public function hasObtained(param1:int) : Boolean
      {
         var _loc4_:IChatBubbleIdentity = null;
         if(materialsMap[param1] == null)
         {
            return false;
         }
         var _loc2_:ChatBubble = this.getBubbleById(param1);
         if(_loc2_ == null)
         {
            return false;
         }
         if(param1 == this._defaultId)
         {
            return true;
         }
         if(_loc2_.conditionType == ChatBubbleTypes.DEFAULT)
         {
            return true;
         }
         if(_loc2_.conditionType == ChatBubbleTypes.IDENTITY)
         {
            _loc4_ = ChatBubbleIdentityFactory.create(_loc2_.conditionParam);
            return _loc4_ != null && _loc4_.hasObtained(_loc2_.conditionParam);
         }
         if(_loc2_.conditionType == ChatBubbleTypes.ITEM_IDENTITY)
         {
            return this.itemQuantity(_loc2_.conditionItemId) >= _loc2_.conditionItemQuantity;
         }
         var _loc3_:UserMaterial = getMyMaterialById(param1);
         return _loc3_ != null && _loc3_.available > 0;
      }
      
      public function canUse(param1:int) : Boolean
      {
         var _loc2_:ChatBubble = this.getBubbleById(param1);
         return _loc2_ != null && Boolean(_loc2_.playerVisible) && this.hasObtained(param1);
      }
      
      private function itemQuantity(param1:int) : Number
      {
         if(this._items == null)
         {
            this.connectItems();
         }
         var _loc2_:Number = this._items == null ? 0 : Number(this._items.getMyItemQuantityById(param1));
         return isFinite(_loc2_) && _loc2_ > 0 ? _loc2_ : 0;
      }
      
      private function connectItems() : void
      {
         if(this._items != null || this._requestingItems || ServiceContainer.instance == null)
         {
            return;
         }
         this._requestingItems = true;
         try
         {
            ServiceContainer.tryGetService(IItemService,this.onItemsReady,this);
         }
         catch(error:Error)
         {
            _requestingItems = false;
         }
      }
      
      private function onItemsReady(param1:Object, param2:Object = null) : void
      {
         this._requestingItems = false;
         var _loc3_:IItemService = param1 as IItemService;
         if(_loc3_ == null || this._items == _loc3_)
         {
            return;
         }
         this._items = _loc3_;
         this._items.addEventListener(ChangeableCollectionEvent.onObjectPropertyChanged,this.onConditionItemChanged);
         this.notifyInventoryChanged();
      }
      
      private function onConditionItemChanged(param1:ChangeableCollectionEvent) : void
      {
         var _loc3_:ChatBubble = null;
         var _loc2_:UserMaterial = param1.object as UserMaterial;
         if(_loc2_ == null)
         {
            return;
         }
         for each(_loc3_ in this._definitions)
         {
            if(_loc3_.conditionType == ChatBubbleTypes.ITEM_IDENTITY && _loc3_.conditionItemId == _loc2_.materialId)
            {
               this.notifyInventoryChanged();
               return;
            }
         }
      }
      
      private function onInventoryChanged(param1:Event) : void
      {
         this.notifyInventoryChanged();
      }
      
      override public function getView(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:ApplicationDomain = null) : MaterialViewContainer
      {
         var materialId:int = param1;
         var width:int = param2;
         var height:int = param3;
         var autoLoad:Boolean = param4;
         var domain:ApplicationDomain = param5;
         return new ChatBubbleCreator(this).getView(materialId,function(param1:MaterialViewContainer):void
         {
            onGetView(materialId,param1);
         },this,width,height,autoLoad,domain);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         return new ChatBubbleCreator(this).getView2D(param1,param2,param3,param4);
      }
      
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         new ChatBubbleCreator(this).setView(param1,param2,null,this,param3);
      }
   }
}

