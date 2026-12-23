// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.loader
{
   import flash.system.ApplicationDomain;
   import flash.utils.getDefinitionByName;
   import mmo.common.InstanceUtil;
   import mmo.common.ProgressFullSprite;
   import mmo.loader.CustomLoader;
   import mmo.loader.CustomLoaderEvent;
   import mmo.loader.scheduler.ResPriority;
   import mmo.loader.scheduler.ResScheduler;
   
   public class LoadResUtil
   {
      
      public function LoadResUtil()
      {
         super();
      }
      
      public static function downloadTempResHelper(param1:String, param2:String, param3:Function, param4:* = null, param5:Boolean = false) : void
      {
         downloadTempResHandle(param1,param2,param3,param4,param5,true);
      }
      
      public static function downloadResHelper(param1:String, param2:String, param3:Function, param4:* = null) : void
      {
         downloadResHandle(param1,param2,param3,param4,true);
      }
      
      public static function downloadTempResNoLockHelper(param1:String, param2:String, param3:Function, param4:* = null, param5:Boolean = false, param6:Boolean = true) : void
      {
         downloadTempResHandle(param1,param2,param3,param4,param5,false);
      }
      
      public static function downloadResNoLockHelper(param1:String, param2:String, param3:Function, param4:* = null) : void
      {
         downloadResHandle(param1,param2,param3,param4,false);
      }
      
      private static function downloadResHandle(param1:String, param2:String, param3:Function, param4:* = null, param5:Boolean = true) : void
      {
         var cls:Class = null;
         var res:* = undefined;
         var fileUrl:String = param1;
         var clsStr:String = param2;
         var completeCallback:Function = param3;
         var thisObj:* = param4;
         var withLock:Boolean = param5;
         if(ApplicationDomain.currentDomain.hasDefinition(clsStr))
         {
            cls = getDefinitionByName(clsStr) as Class;
            res = new cls();
            completeCallback.apply(thisObj,[res]);
         }
         else
         {
            if(withLock)
            {
               ProgressFullSprite.show();
            }
            ResScheduler.getResource(fileUrl,function(param1:*):void
            {
               if(withLock)
               {
                  ProgressFullSprite.close();
               }
               completeCallback.apply(thisObj,[param1]);
            },clsStr);
         }
      }
      
      private static function downloadTempResHandle(param1:String, param2:String, param3:Function, param4:* = null, param5:Boolean = false, param6:Boolean = true) : void
      {
         var fileUrl:String = param1;
         var clsStr:String = param2;
         var completeCallback:Function = param3;
         var thisObj:* = param4;
         var returnDomian:Boolean = param5;
         var withLock:Boolean = param6;
         if(withLock)
         {
            ProgressFullSprite.show();
         }
         ResScheduler.getTempResource(fileUrl,function(param1:*, param2:ApplicationDomain):void
         {
            if(withLock)
            {
               ProgressFullSprite.close();
            }
            var _loc3_:Array = returnDomian == true ? [param1,param2] : [param1];
            completeCallback.apply(thisObj,_loc3_);
         },clsStr);
      }
      
      public static function initTempDomain(param1:String, param2:Function, param3:Boolean = true) : void
      {
         var onGetRes:Function = null;
         var url:String = param1;
         var callback:Function = param2;
         var withLock:Boolean = param3;
         onGetRes = function(param1:*, param2:ApplicationDomain):void
         {
            if(withLock)
            {
               ProgressFullSprite.close();
            }
            if(callback != null)
            {
               callback.apply(null,[param2]);
            }
         };
         if(withLock)
         {
            ProgressFullSprite.show(false);
         }
         ResScheduler.getTempResource(url,onGetRes);
      }
      
      public static function getResInDomian(param1:String, param2:String, param3:Function, param4:ApplicationDomain, param5:Boolean = true) : void
      {
         var res:* = undefined;
         var onGetRes:Function = null;
         var url:String = param1;
         var cls:String = param2;
         var callback:Function = param3;
         var domain:ApplicationDomain = param4;
         var withLock:Boolean = param5;
         onGetRes = function(param1:*):void
         {
            if(withLock)
            {
               ProgressFullSprite.close();
            }
            res = InstanceUtil.getInstance(cls,domain);
            callback.apply(null,[res]);
         };
         if(domain == null)
         {
            throw new Error("LoadResUtil.getResInDomian error: domain 不能为 null");
         }
         res = InstanceUtil.getInstance(cls,domain);
         if(res != null)
         {
            callback.apply(null,[res]);
            return;
         }
         if(withLock)
         {
            ProgressFullSprite.show(false);
         }
         ResScheduler.getResource(url,onGetRes,"",null,null,ResPriority.NORMAL,true,domain);
      }
      
      public static function loadListRes(param1:Array, param2:int, param3:Function, param4:Function = null, param5:ApplicationDomain = null) : void
      {
         var customLoader:CustomLoader = null;
         var onLoadSuc:Function = null;
         var onLoadErr:Function = null;
         var downLoadList:Array = param1;
         var loadingSpriteType:int = param2;
         var completedCallback:Function = param3;
         var errorCallback:Function = param4;
         var domain:ApplicationDomain = param5;
         onLoadSuc = function(param1:CustomLoaderEvent):void
         {
            customLoader.removeEventListener(CustomLoaderEvent.onError,onLoadSuc);
            customLoader.removeEventListener(CustomLoaderEvent.onLoadCompleted,onLoadErr);
            completedCallback.apply();
         };
         onLoadErr = function(param1:CustomLoaderEvent):void
         {
            customLoader.removeEventListener(CustomLoaderEvent.onError,onLoadSuc);
            customLoader.removeEventListener(CustomLoaderEvent.onLoadCompleted,onLoadErr);
            errorCallback.apply();
         };
         if(downLoadList.length == 0)
         {
            completedCallback.apply();
            return;
         }
         customLoader = new CustomLoader(ResPriority.NORMAL,false,domain);
         customLoader.addEventListener(CustomLoaderEvent.onError,onLoadErr);
         customLoader.addEventListener(CustomLoaderEvent.onLoadCompleted,onLoadSuc);
         customLoader.load(downLoadList,loadingSpriteType);
      }
      
      public static function loadRes(param1:String, param2:String, param3:Function, param4:ApplicationDomain, param5:Boolean = true) : void
      {
         var url:String = param1;
         var cls:String = param2;
         var callback:Function = param3;
         var domain:ApplicationDomain = param4;
         var withLock:Boolean = param5;
         if(callback.length == 0)
         {
            if(domain.hasDefinition(cls))
            {
               callback();
               return;
            }
            if(withLock)
            {
               ProgressFullSprite.show(false);
            }
            ResScheduler.getResource(url,function(param1:*):*
            {
               if(withLock)
               {
                  ProgressFullSprite.close();
               }
               callback();
            },"",null,null,ResPriority.NORMAL,true,domain);
         }
         else
         {
            getResInDomian(url,cls,callback,domain,withLock);
         }
      }
   }
}

