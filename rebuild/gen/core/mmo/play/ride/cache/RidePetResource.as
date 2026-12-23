// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.ride.cache
{
   import flash.system.ApplicationDomain;
   import flash.utils.ByteArray;
   import mmo.common.event.EnterFrameManager;
   import mmo.interfaces.IDispose;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.avatar.ridepet.RidePetSkinInfo;
   import mmo.interfaces.avatar.skininfo.SkinInfoFactory;
   import mmo.interfaces.callback.FunCallInfo;
   import mmo.interfaces.pet.ride.IRideService;
   import mmo.interfaces.pet.ride.IRideServiceV2;
   import mmo.loader.scheduler.ResScheduler;
   
   public class RidePetResource implements IDispose
   {
      
      private static const RidePetUrlPattern:String = "ridepet#VER#/ridepet#ID#";
      
      private static const ConfigClassPattern:String = "mmo.ridepet#VER#.pet#ID#.Config_ConfigRes";
      
      private static const SkillInfoClassPattern:String = "mmo.ridepet#VER#.pet#ID#.Pet#ID#_SkinInfo";
      
      private var _petId:int;
      
      private var _priority:int;
      
      private var _useCount:int;
      
      private var _isCatched:Boolean = false;
      
      private var _loadedCallback:FunCallInfo;
      
      private var _cachedCallbackList:Vector.<FunCallInfo> = new Vector.<FunCallInfo>();
      
      private var _actionMap:Object = {};
      
      private var _actionList:Vector.<RidePetActionInfo> = new Vector.<RidePetActionInfo>();
      
      private var _processActionCount:int = 0;
      
      private var _isDisposed:Boolean = false;
      
      private var _skinInfo:RidePetSkinInfo;
      
      public function RidePetResource(param1:int, param2:int)
      {
         super();
         this._petId = param1;
         this._priority = param2;
      }
      
      internal static function get VER() : String
      {
         var _loc1_:IRideService = ServiceContainer.getService(IRideService);
         if(_loc1_ is IRideServiceV2)
         {
            return "v2";
         }
         return "";
      }
      
      public function get petId() : int
      {
         return this._petId;
      }
      
      public function get skinInfo() : RidePetSkinInfo
      {
         return this._skinInfo;
      }
      
      public function get isCached() : Boolean
      {
         return this._isCatched;
      }
      
      public function get useCount() : int
      {
         return this._useCount;
      }
      
      public function get isDisposed() : Boolean
      {
         return this._isDisposed;
      }
      
      public function getActionResource(param1:String) : RidePetActionInfo
      {
         return this._actionMap[param1];
      }
      
      public function addUseCount() : void
      {
         ++this._useCount;
      }
      
      public function decUseCount() : void
      {
         --this._useCount;
         if(this._useCount < 0)
         {
            throw new Error("处理错误？");
         }
         if(this._useCount == 0)
         {
            this.dispose();
         }
      }
      
      internal function pushCachedCallback(param1:FunCallInfo) : void
      {
         this._cachedCallbackList.push(param1);
      }
      
      internal function loadResource(param1:FunCallInfo) : void
      {
         this._loadedCallback = param1;
         var _loc2_:String = RidePetUrlPattern.replace("#VER#",VER).replace("#ID#",this._petId);
         ResScheduler.getTempResource(_loc2_,this.onGetResource,"",null,null,this._priority);
      }
      
      private function onGetResource(param1:*, param2:ApplicationDomain) : void
      {
         var _loc5_:XML = null;
         var _loc6_:String = null;
         var _loc7_:RidePetActionInfo = null;
         this._skinInfo = this.getSkinInfo(param2);
         var _loc3_:XML = this.getConfigXml(param2);
         var _loc4_:XMLList = _loc3_.Action;
         for each(_loc5_ in _loc4_)
         {
            _loc6_ = _loc5_.@name;
            _loc7_ = new RidePetActionInfo(this._petId,_loc6_,_loc5_,param2);
            this._actionMap[_loc6_] = _loc7_;
            this._actionList.push(_loc7_);
         }
         EnterFrameManager.instance.registerNextFrame(this.processNextAction);
      }
      
      private function getConfigXml(param1:ApplicationDomain) : XML
      {
         var _loc2_:String = ConfigClassPattern.replace("#VER#",VER).replace("#ID#",this._petId);
         var _loc3_:Class = param1.getDefinition(_loc2_) as Class;
         var _loc4_:ByteArray = new _loc3_();
         return new XML(_loc4_.readUTFBytes(_loc4_.length));
      }
      
      private function getSkinInfo(param1:ApplicationDomain) : RidePetSkinInfo
      {
         var _loc3_:Class = null;
         var _loc2_:String = SkillInfoClassPattern.replace("#VER#",VER).replace(/#ID#/g,this._petId);
         if(param1.hasDefinition(_loc2_))
         {
            _loc3_ = param1.getDefinition(_loc2_) as Class;
            return new _loc3_();
         }
         return SkinInfoFactory.NEW_RIDE_PET;
      }
      
      private function processNextAction() : void
      {
         var _loc1_:RidePetActionInfo = this._actionList[this._processActionCount];
         _loc1_.process(new FunCallInfo(this.onActionProcessed));
      }
      
      private function onActionProcessed() : void
      {
         ++this._processActionCount;
         if(this._processActionCount >= this._actionList.length)
         {
            this.onProcessed();
            return;
         }
         EnterFrameManager.instance.registerNextFrame(this.processNextAction);
      }
      
      private function onProcessed() : void
      {
         var _loc1_:FunCallInfo = null;
         this._isCatched = true;
         this._loadedCallback.apply();
         this._loadedCallback = null;
         for each(_loc1_ in this._cachedCallbackList)
         {
            _loc1_.apply([this]);
         }
         this._cachedCallbackList = null;
      }
      
      public function dispose() : void
      {
         var _loc1_:RidePetActionInfo = null;
         this._isDisposed = true;
         for each(_loc1_ in this._actionList)
         {
            _loc1_.dispose();
         }
         this._actionList = null;
         this._actionMap = null;
         this._loadedCallback = null;
         this._cachedCallbackList = null;
         this._skinInfo = null;
      }
   }
}

