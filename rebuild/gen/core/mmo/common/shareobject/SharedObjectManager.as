// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.shareobject
{
   import com.adobe.crypto.MD5;
   import flash.events.NetStatusEvent;
   import flash.net.SharedObject;
   import flash.system.ApplicationDomain;
   import mmo.common.user.UserInfo;
   import mmo.config.ConfigReader;
   
   public class SharedObjectManager
   {
      
      private static var _instance:SharedObjectManager;
      
      private static var so:SharedObject;
      
      private static var oldSo:SharedObject;
      
      private static var hasRefuseLocalSave:Boolean;
      
      public static var aoqiCacheClass:Object;
      
      private static const SO_NAME:String = "AolaAccessInfo";
      
      private static var isInit:Boolean = false;
      
      private static const recordCounts:int = 5;
      
      public static var aoqiCacheDomain:ApplicationDomain = new ApplicationDomain(ApplicationDomain.currentDomain);
      
      private static var _isCache:Boolean = false;
      
      public function SharedObjectManager()
      {
         super();
         if(!isInit)
         {
            this.initShareObject();
            this.validateVersion();
            isInit = true;
         }
      }
      
      public static function get instance() : SharedObjectManager
      {
         if(_instance == null)
         {
            _instance = new SharedObjectManager();
         }
         return _instance;
      }
      
      public function refreshLocalAvatarInfo(param1:String) : void
      {
         var _loc2_:UserLocalInfo = this.getUserLocalInfo(UserInfo.userName);
         if(_loc2_ != null)
         {
            _loc2_.myAvatar = param1;
            this.updateSharedObject(_loc2_);
         }
      }
      
      public function refreshLocalNameInfo(param1:String) : void
      {
         var _loc2_:UserLocalInfo = this.getUserLocalInfo(UserInfo.userName);
         if(_loc2_ != null)
         {
            _loc2_.mySceneName = param1;
            this.updateSharedObject(_loc2_);
         }
      }
      
      private function initShareObject() : void
      {
         var _loc1_:String = null;
         this.initSharedObjectOnRootPath();
         if(so.data.accessInfo != undefined)
         {
            return;
         }
         if(this.isOldSharedObjectExist())
         {
            so.data.accessInfo = new AccessInfo();
            so.data.accessInfo = oldSo.data.accessInfo;
         }
         else
         {
            _loc1_ = ConfigReader.instance.xmlDocument.version;
            so.data.accessInfo = new AccessInfo();
            so.data.accessInfo.version = _loc1_;
         }
      }
      
      private function isOldSharedObjectExist() : Boolean
      {
         try
         {
            oldSo = SharedObject.getLocal(SO_NAME);
         }
         catch(error:Error)
         {
            return false;
         }
         return oldSo.data.accessInfo != undefined;
      }
      
      private function validateVersion() : void
      {
         var _loc1_:String = ConfigReader.instance.xmlDocument.version;
         if(so.data.accessInfo != undefined && _loc1_ != so.data.accessInfo.version)
         {
            so.clear();
            this.initSharedObjectOnRootPath();
            so.data.accessInfo = new AccessInfo();
            so.data.accessInfo.version = _loc1_;
         }
      }
      
      private function initSharedObjectOnRootPath() : void
      {
         so = SharedObject.getLocal(SO_NAME,"/");
      }
      
      public function getLocalUsers() : Array
      {
         var _loc2_:Boolean = false;
         var _loc3_:String = null;
         var _loc1_:Array = this.accessInfo.users;
         if(_loc1_ == null && !_isCache)
         {
            if(!aoqiCacheClass)
            {
               return null;
            }
            _loc1_ = aoqiCacheClass.getAllLocalUserInfo();
            this.save9aoqiCache();
         }
         else
         {
            _loc2_ = true;
            var _loc4_:int = 0;
            var _loc5_:* = _loc1_;
            for(_loc3_ in _loc5_)
            {
               _loc2_ = false;
            }
            if(_loc2_ && !_isCache)
            {
               if(!aoqiCacheClass)
               {
                  return null;
               }
               _loc1_ = aoqiCacheClass.getAllLocalUserInfo();
               this.save9aoqiCache();
            }
         }
         if(_loc1_ == null)
         {
            return null;
         }
         return _loc1_;
      }
      
      public function hasAccessInfo() : Boolean
      {
         if(this.getUsersMap() == null)
         {
            return false;
         }
         return this.getUsersMap().length > 0;
      }
      
      private function getUserInfoIndexByName(param1:String) : int
      {
         var _loc2_:Array = this.getUsersMap();
         if(_loc2_ == null)
         {
            return -1;
         }
         var _loc3_:int = int(_loc2_.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            if(_loc2_[_loc4_].myName == param1)
            {
               return _loc4_;
            }
            _loc4_++;
         }
         return -1;
      }
      
      public function updateSharedObject(param1:UserLocalInfo) : void
      {
         if(hasRefuseLocalSave)
         {
            return;
         }
         param1.clearPassword();
         var _loc2_:int = this.getUserInfoIndexByName(param1.myName);
         if(_loc2_ != -1)
         {
            so.data.accessInfo.users.splice(_loc2_,1);
            if(param1.isNeedToRecord())
            {
               so.data.accessInfo.users.push(param1);
            }
         }
         else if(param1.isNeedToRecord())
         {
            so.data.accessInfo.users.push(param1);
         }
         if(so.data.accessInfo.users.length > recordCounts)
         {
            so.data.accessInfo.users.shift();
         }
         this.flush();
      }
      
      public function getUserLocalInfo(param1:String) : UserLocalInfo
      {
         var _loc4_:Object = null;
         var _loc2_:Array = this.getLocalUsers();
         var _loc3_:int = this.getUserInfoIndexByName(param1);
         if(_loc3_ == -1)
         {
            return null;
         }
         _loc4_ = _loc2_[_loc3_];
         return new UserLocalInfo(_loc4_.myName,_loc4_.myPassword,_loc4_.mySceneName,_loc4_.isRememberMyName,_loc4_.isRememberMyPassword,_loc4_.myAvatar,_loc4_.isAutoLogin,_loc4_.token,_loc4_.QQOpenId,_loc4_.QQNickName,_loc4_.QQGender);
      }
      
      private function onFlushStatus(param1:NetStatusEvent) : void
      {
         switch(param1.info.code)
         {
            case "SharedObject.Flush.Success":
               break;
            case "SharedObject.Flush.Failed":
               hasRefuseLocalSave = true;
         }
         so.removeEventListener(NetStatusEvent.NET_STATUS,this.onFlushStatus);
      }
      
      private function getUsersMap() : Array
      {
         var _loc2_:Boolean = false;
         var _loc3_:String = null;
         var _loc1_:Array = this.accessInfo.users;
         if(_loc1_ == null && !_isCache)
         {
            if(!aoqiCacheClass)
            {
               return null;
            }
            _loc1_ = aoqiCacheClass.getAllLocalUserInfo();
            this.save9aoqiCache();
         }
         else
         {
            _loc2_ = true;
            var _loc4_:int = 0;
            var _loc5_:* = _loc1_;
            for(_loc3_ in _loc5_)
            {
               _loc2_ = false;
            }
            if(_loc2_ && !_isCache)
            {
               if(!aoqiCacheClass)
               {
                  return null;
               }
               _loc1_ = aoqiCacheClass.getAllLocalUserInfo();
               this.save9aoqiCache();
            }
         }
         if(_loc1_ == null)
         {
            return null;
         }
         return _loc1_;
      }
      
      private function get accessInfo() : Object
      {
         return so.data.accessInfo;
      }
      
      private function set accessInfo(param1:Object) : void
      {
         so.data.accessInfo = param1;
      }
      
      private function save9aoqiCache() : void
      {
         var _loc2_:* = undefined;
         var _loc1_:Array = aoqiCacheClass.getAllLocalUserInfo();
         if(_loc1_ != null)
         {
            _loc2_ = 0;
            while(_loc2_ < _loc1_.length)
            {
               if(!this.isHashPassword(_loc1_[_loc2_].myPassword))
               {
                  _loc1_[_loc2_].myPassword = MD5.hash(_loc1_[_loc2_].myPassword);
               }
               this.accessInfo.users[_loc2_] = _loc1_[_loc2_];
               _loc2_++;
            }
         }
         _isCache = true;
         this.flush();
      }
      
      private function isHashPassword(param1:String) : Boolean
      {
         if(param1 == null || param1.length < 1)
         {
            return true;
         }
         if(param1.length > 31)
         {
            return true;
         }
         return false;
      }
      
      private function flush() : void
      {
         if(hasRefuseLocalSave)
         {
            return;
         }
         so.addEventListener(NetStatusEvent.NET_STATUS,this.onFlushStatus);
         try
         {
            so.flush();
         }
         catch(err:Error)
         {
         }
      }
   }
}

