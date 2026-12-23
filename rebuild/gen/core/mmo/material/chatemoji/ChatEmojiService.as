// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.chatemoji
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
   import mmo.interfaces.material.chatemoji.ChatEmoji;
   import mmo.interfaces.material.chatemoji.ChatEmojiTypes;
   import mmo.interfaces.material.chatemoji.IChatEmojiService;
   import mmo.material.chatemoji.identity.ChatEmojiIdentityFactory;
   import mmo.material.chatemoji.identity.IChatEmojiIdentity;
   
   public class ChatEmojiService extends AbstractMaterialService implements IChatEmojiService
   {
      
      private var _definitions:Array = [];
      
      private var _pendingInventory:Array = [];
      
      private var _configured:Boolean = false;
      
      private var _initialized:Boolean = false;
      
      private var _unknownDefinitions:Object = {};
      
      public function ChatEmojiService()
      {
         super();
         addEventListener(ChangeableCollectionEvent.onObjectPropertyChanged,this.onInventoryChanged);
      }
      
      private function configure(param1:Array) : void
      {
         var _loc3_:ChatEmoji = null;
         var _loc4_:UserMaterial = null;
         if(this._configured)
         {
            throw new Error("ChatEmoji配置已安装，换号请重建服务");
         }
         if(param1 == null)
         {
            throw new ArgumentError("ChatEmoji配置为空");
         }
         var _loc2_:Object = {};
         for each(_loc3_ in param1)
         {
            if(_loc3_ == null || _loc3_.id <= 0 || _loc2_[_loc3_.id] != null)
            {
               throw new ArgumentError("ChatEmoji编号无效或重复");
            }
            _loc2_[_loc3_.id] = _loc3_;
         }
         materialsMap = _loc2_;
         this._definitions = param1.concat();
         this._configured = true;
         for each(_loc4_ in getObjects())
         {
            if(_loc4_ is ChatUserMaterial && _loc2_[_loc4_.materialId] != null)
            {
               ChatUserMaterial(_loc4_).bindDefinition(_loc2_[_loc4_.materialId]);
            }
         }
         this.loadInventory();
         dispatchEvent(new Event(Event.CHANGE));
      }
      
      override public function init() : void
      {
         var _loc3_:Array = null;
         var _loc4_:ChatEmoji = null;
         if(this._initialized)
         {
            return;
         }
         var _loc1_:IGetMaterialDataService = ServiceContainer.getService(IGetMaterialDataService) as IGetMaterialDataService;
         var _loc2_:Array = _loc1_.getMaterialData(this.materialType) as Array;
         this._pendingInventory = _loc2_ == null ? [] : _loc2_.concat();
         if(!this._configured)
         {
            _loc3_ = [];
            for each(_loc4_ in ChatEmojiData.DATA)
            {
               _loc3_.push(_loc4_);
            }
            _loc3_.sortOn("id",Array.NUMERIC);
            this.configure(_loc3_);
         }
         else
         {
            this.loadInventory();
         }
         this._initialized = true;
         onInited();
      }
      
      private function loadInventory() : void
      {
         var _loc1_:Object = null;
         var _loc2_:UserMaterial = null;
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
      
      private function createUnknownDefinition(param1:int) : ChatEmoji
      {
         return new ChatEmoji(param1,"","","",ChatEmojiTypes.INLINE,ChatEmojiTypes.MATERIAL,"",false,"",0,"");
      }
      
      override public function get materialType() : int
      {
         return MaterialTypes.CHAT_EMOJI;
      }
      
      override public function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial
      {
         var _loc4_:ChatEmoji = this.getMaterialById(param1) as ChatEmoji;
         if(_loc4_ == null)
         {
            _loc4_ = this.createUnknownDefinition(param1);
            this._unknownDefinitions[param1] = _loc4_;
         }
         return new ChatUserMaterial(_loc4_,this.materialType,param2,param3);
      }
      
      override public function getMaterialById(param1:int) : Material
      {
         var _loc2_:ChatEmoji = null;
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
      
      private function getExpressionById(param1:int) : ChatEmoji
      {
         return materialsMap[param1] as ChatEmoji;
      }
      
      public function renderEmoji(param1:Object, param2:int, param3:ApplicationDomain = null, param4:Object = null) : IChatMaterialRender
      {
         var _loc5_:ChatEmoji = this._configured ? this.getExpressionById(param2) : ChatEmojiData.DATA[param2] as ChatEmoji;
         return new ChatEmojiRender(param1,_loc5_,param3,param4);
      }
      
      public function getAllExpressions() : Array
      {
         return this._definitions.concat();
      }
      
      public function hasObtained(param1:int) : Boolean
      {
         var _loc4_:IChatEmojiIdentity = null;
         if(materialsMap[param1] == null)
         {
            return false;
         }
         var _loc2_:ChatEmoji = this.getExpressionById(param1);
         if(_loc2_ == null)
         {
            return false;
         }
         if(_loc2_.conditionType == ChatEmojiTypes.DEFAULT)
         {
            return true;
         }
         if(_loc2_.conditionType == ChatEmojiTypes.IDENTITY)
         {
            _loc4_ = ChatEmojiIdentityFactory.create(_loc2_.conditionParam);
            return _loc4_ != null && _loc4_.hasObtained(_loc2_.conditionParam);
         }
         var _loc3_:UserMaterial = getMyMaterialById(param1);
         return _loc3_ != null && _loc3_.available > 0;
      }
      
      public function canUse(param1:int) : Boolean
      {
         var _loc2_:ChatEmoji = this.getExpressionById(param1);
         return _loc2_ != null && Boolean(_loc2_.playerVisible) && this.hasObtained(param1);
      }
      
      private function onInventoryChanged(param1:Event) : void
      {
         dispatchEvent(new ChatMaterialEvent());
      }
      
      override public function getView(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:ApplicationDomain = null) : MaterialViewContainer
      {
         var materialId:int = param1;
         var width:int = param2;
         var height:int = param3;
         var autoLoad:Boolean = param4;
         var domain:ApplicationDomain = param5;
         return new ChatEmojiCreator(this.getExpressionById(materialId)).getView(materialId,function(param1:MaterialViewContainer):void
         {
            onGetView(materialId,param1);
         },this,width,height,autoLoad,domain);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         return new ChatEmojiCreator(this.getExpressionById(param1)).getView2D(param1,param2,param3,param4);
      }
      
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         new ChatEmojiCreator(this.getExpressionById(param2)).setView(param1,param2,null,this,param3);
      }
   }
}

