// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.chat
{
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.SecurityErrorEvent;
   import flash.events.TimerEvent;
   import flash.net.URLLoader;
   import flash.net.URLLoaderDataFormat;
   import flash.net.URLRequest;
   import flash.utils.ByteArray;
   import flash.utils.Timer;
   import flash.utils.setTimeout;
   import mmo.interfaces.IDispose;
   import mmo.loader.scheduler.VersManager;
   
   public final class ChatMaterialAssetLoader
   {
      
      private static var _bytes:Object = {};
      
      private static var _users:Object = {};
      
      private static var _pending:Object = {};
      
      public function ChatMaterialAssetLoader()
      {
         super();
      }
      
      public static function load(param1:String, param2:Function, param3:Function, param4:Function = null) : IDispose
      {
         var start:Boolean;
         var finish:Function;
         var lease:ChatMaterialRenderScope = null;
         var source:URLRequest = null;
         var key:String = null;
         var entry:Object = null;
         var listener:Object = null;
         var loader:URLLoader = null;
         var timer:Timer = null;
         var complete:Function = null;
         var failed:Function = null;
         var timeout:Function = null;
         var path:String = param1;
         var success:Function = param2;
         var failure:Function = param3;
         var request:Function = param4;
         lease = new ChatMaterialRenderScope();
         try
         {
            source = request == null ? defaultRequest(path) : request(path) as URLRequest;
            if(source == null || source.url == null || source.url == "")
            {
               throw new ArgumentError("聊天物品资源 URLRequest 不可用：" + path);
            }
         }
         catch(error:Error)
         {
            if(failure != null)
            {
               failure(error);
            }
            return lease;
         }
         key = source.url;
         retain(key,lease);
         if(_bytes[key] != null)
         {
            deliver(success,failure,_bytes[key] as ByteArray);
            return lease;
         }
         entry = _pending[key];
         start = entry == null;
         if(start)
         {
            entry = {
               "loader":new URLLoader(),
               "timer":new Timer(12000,1),
               "listeners":[]
            };
            _pending[key] = entry;
         }
         listener = {
            "success":success,
            "failure":failure,
            "alive":true
         };
         entry.listeners.push(listener);
         lease.add(function():void
         {
            var _loc1_:Object = null;
            listener.alive = false;
            if(_pending[key] !== entry)
            {
               return;
            }
            for each(_loc1_ in entry.listeners)
            {
               if(Boolean(_loc1_.alive))
               {
                  return;
               }
            }
            delete _pending[key];
            entry.close();
            entry.listeners = [];
         });
         if(!start)
         {
            return lease;
         }
         loader = entry.loader as URLLoader;
         timer = entry.timer as Timer;
         complete = function(param1:Event):void
         {
            var _loc2_:ByteArray = loader.data as ByteArray;
            if(_loc2_ == null || _loc2_.length == 0)
            {
               finish(new Error("聊天物品资源为空：" + path));
            }
            else
            {
               finish(null,_loc2_);
            }
         };
         failed = function(param1:Event):void
         {
            finish(new Error("聊天物品资源加载失败：" + path));
         };
         timeout = function(param1:TimerEvent):void
         {
            finish(new Error("聊天物品资源加载超时：" + path));
         };
         entry.close = function():void
         {
            timer.stop();
            timer.removeEventListener(TimerEvent.TIMER_COMPLETE,timeout);
            loader.removeEventListener(Event.COMPLETE,complete);
            loader.removeEventListener(IOErrorEvent.IO_ERROR,failed);
            loader.removeEventListener(SecurityErrorEvent.SECURITY_ERROR,failed);
            try
            {
               loader.close();
            }
            catch(ignored:Error)
            {
            }
            loader.data = null;
         };
         finish = function(param1:Error, param2:ByteArray = null):void
         {
            var _loc4_:Object = null;
            if(_pending[key] !== entry)
            {
               return;
            }
            delete _pending[key];
            entry.close();
            if(param1 == null)
            {
               _bytes[key] = param2;
            }
            var _loc3_:Array = entry.listeners.concat();
            entry.listeners = [];
            for each(_loc4_ in _loc3_)
            {
               if(_loc4_.alive)
               {
                  _loc4_.alive = false;
                  if(param1 == null)
                  {
                     deliver(_loc4_.success,_loc4_.failure,param2);
                  }
                  else if(_loc4_.failure != null)
                  {
                     try
                     {
                        _loc4_.failure(param1);
                     }
                     catch(ignoredCallback:Error)
                     {
                     }
                     continue;
                  }
               }
            }
         };
         loader.dataFormat = URLLoaderDataFormat.BINARY;
         loader.addEventListener(Event.COMPLETE,complete);
         loader.addEventListener(IOErrorEvent.IO_ERROR,failed);
         loader.addEventListener(SecurityErrorEvent.SECURITY_ERROR,failed);
         timer.addEventListener(TimerEvent.TIMER_COMPLETE,timeout);
         timer.start();
         try
         {
            loader.load(source);
         }
         catch(loadError:Error)
         {
            finish(loadError);
         }
         return lease;
      }
      
      private static function retain(param1:String, param2:ChatMaterialRenderScope) : void
      {
         var key:String = param1;
         var lease:ChatMaterialRenderScope = param2;
         _users[key] = int(_users[key]) + 1;
         lease.add(function():void
         {
            _users[key] = int(_users[key]) - 1;
            if(int(_users[key]) != 0)
            {
               return;
            }
            setTimeout(function():void
            {
               if(int(_users[key]) != 0)
               {
                  return;
               }
               delete _users[key];
               delete _bytes[key];
            },0);
         });
      }
      
      private static function defaultRequest(param1:String) : URLRequest
      {
         if(param1.indexOf("://") >= 0 || param1.indexOf("?") >= 0 || VersManager.version == null || VersManager.version == "")
         {
            return new URLRequest(param1);
         }
         return VersManager.getVerURLRequest(param1);
      }
      
      private static function deliver(param1:Function, param2:Function, param3:ByteArray) : void
      {
         var copy:ByteArray = null;
         var success:Function = param1;
         var failure:Function = param2;
         var bytes:ByteArray = param3;
         try
         {
            copy = new ByteArray();
            copy.writeBytes(bytes,0,bytes.length);
            copy.position = 0;
            success(copy);
         }
         catch(error:Error)
         {
            if(failure != null)
            {
               try
               {
                  failure(error);
               }
               catch(ignored:Error)
               {
               }
            }
         }
      }
   }
}

