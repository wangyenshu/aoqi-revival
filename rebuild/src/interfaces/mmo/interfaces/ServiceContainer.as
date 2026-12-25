package mmo.interfaces
{
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.revival.Trace;
   import mmo.revival.standin.StandIns;
   import mmo.revival.UiSkin2014;
   import flash.utils.Dictionary;
   import flash.utils.getQualifiedClassName;
   import mmo.config.ConfigReader;
   import mmo.config.BuyMaterialConfig;
   import mmo.interfaces.material.IMaterialFactory;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.servicebuilder.ServiceBuildContext;
   import mmo.interfaces.servicebuilder.ServiceBuilder;
   
   public class ServiceContainer extends Sprite
   {
      // The stand-ins of later services (tools/gen_standins.py), kept in this library.
      private static const STAND_INS:Array = StandIns.ALL;
      // The Flash components and skins of the lost 2014 library/uiskin (rebuild/src/uiskin).
      private static const UI_SKIN:Array = UiSkin2014.ALL;
      // Configuration classes of later config.swf files that live modules read by name.
      private static const CONFIGS:Array = [BuyMaterialConfig];

      
      private static var _instance:ServiceContainer;
      
      private var serviceInterfaceMap:Object;
      
      private var serviceIdMap:Object;
      
      private var waitingMap:Object;
      
      private var initingServices:Array;
      
      public function ServiceContainer()
      {
         var _loc2_:ServiceInfo = null;
         this.serviceIdMap = {};
         this.serviceInterfaceMap = {};
         this.initingServices = [];
         this.waitingMap = {};
         super();
         CompileInterfaces.compileMe();
         var _loc1_:Array = ServiceConfig.services;
         for each(_loc2_ in _loc1_)
         {
            this.serviceIdMap[_loc2_.id] = _loc2_;
            this.serviceInterfaceMap[_loc2_.interfaceType] = _loc2_;
         }
         _instance = this;
      }
      
      public static function get instance() : ServiceContainer
      {
         return _instance;
      }
      
      public static function getMaterialService(param1:int) : IMaterialService
      {
         var _loc2_:IMaterialFactory = getService(IMaterialFactory);
         return _loc2_.getService(param1);
      }
      
      // REVIVAL: param5 (a temporary resource) as the later modules pass it (the battle module).
      public static function tryGetService(param1:*, param2:Function = null, param3:* = null, param4:Object = null, param5:Boolean = false) : *
      {
         return instance.tryGetService(param1,param2,param3,param4,param5);
      }
      
      public static function tryGetService2D(param1:*, param2:ApplicationDomain, param3:Function = null, param4:* = null, param5:Object = null) : *
      {
         return instance.tryGetService2D(param1,param2,param3,param4,param5);
      }
      
      public static function getService(param1:*, param2:Object = null) : *
      {
         return instance.getService(param1,param2);
      }
      
      private function _tryGetService(param1:ServiceInfo, param2:Function, param3:*, param4:Object, param5:Boolean, param6:ApplicationDomain) : *
      {
         var serviceBuilder:ServiceBuilder = null;
         var context:ServiceBuildContext = null;
         var serviceInfo:ServiceInfo = param1;
         var callback:Function = param2;
         var thisObj:* = param3;
         var params:Object = param4;
         var tempResource:Boolean = param5;
         var domain:ApplicationDomain = param6;
         serviceBuilder = ServiceBuilder.getDownloadBuilder();
         context = new ServiceBuildContext(serviceInfo,null,this,params,tempResource,domain);
         var mycallback:Function = function():void
         {
            var _loc1_:int = int(initingServices.indexOf(serviceInfo.id));
            initingServices.splice(_loc1_,1);
            if(context.service == null)
            {
               // REVIVAL: a module that could not be loaded: the caller, and those waiting for the
               // same service, are called back with no service at once (it threw here, and the boot
               // waited for its LOAD_MS); a callback that cannot do without it is told to the page.
               Trace.log("service " + serviceInfo.id + ": its module could not be loaded (" + serviceInfo.swf + ")");
               serviceBuilder.dispose();
               var waiters:Array = waitingMap[serviceInfo.id] || [];
               waitingMap[serviceInfo.id] = [];
               callBackEmpty(serviceInfo.id, callback, thisObj, params);
               for each(var w:Object in waiters)
               {
                  callBackEmpty(serviceInfo.id, w["cb"], w["to"], w["ps"]);
               }
               return;
            }
            if(callback != null)
            {
               callback.apply(thisObj,[context.service,params]);
            }
            dispatchEvent(new ServiceContainerEvent(ServiceContainerEvent.onGetService,serviceInfo.id,context.service,params));
            serviceBuilder.dispose();
            onBuildedService(serviceInfo);
         };
         context.callback = mycallback;
         return serviceBuilder.build(context);
      }
      
      public function tryGetBuyMaterialService(param1:int, param2:Function = null, param3:* = null, param4:Object = null) : *
      {
         return this.tryGetService("BuyMaterialService" + param1,param2,param3,param4);
      }
      
      private function addWaitingService(param1:ServiceInfo, param2:Function, param3:*, param4:Object, param5:Boolean, param6:ApplicationDomain) : *
      {
         var _loc7_:Array = this.waitingMap[param1.id];
         if(_loc7_ == null)
         {
            _loc7_ = [];
         }
         _loc7_.push({
            "si":param1,
            "cb":param2,
            "to":param3,
            "ps":param4,
            "ts":param5,
            "dm":param6
         });
      }
      
      private static function callBackEmpty(id:String, cb:Function, thisObj:*, params:Object) : void
      {
         if(cb == null)
         {
            return;
         }
         try
         {
            cb.apply(thisObj, [null, params]);
         }
         catch(e:Error)
         {
            Trace.log("service " + id + " missing: its caller stopped (" + e.message + ")");
         }
      }

      /** REVIVAL: the services the container started itself (initOnGet, ServiceInitCommand): the
       *  boot does not start them again (BootLoader.startOne). */
      public static var startedOnGet:Dictionary = new Dictionary(true);

      public static function wasStartedOnGet(s:*) : Boolean
      {
         return s != null && startedOnGet[s] === true;
      }

      /** REVIVAL: set when the boot is done: a service that starts (IInitService) and is first
       *  asked for after it is started on that first use (ServiceInitCommand), as the live loader
       *  does; the boot starts its own services itself (BootLoader). */
      public static var initOnGet:Boolean = false;

      /** REVIVAL: whether the table has the service (an id or an interface): the boot passes over
       *  at once a service of the configuration the table lacks (tryGetService does not call back
       *  for one). */
      public function hasService(param1:*) : Boolean
      {
         return this.getServiceInfo(param1) != null;
      }

      private function getServiceInfo(param1:*) : ServiceInfo
      {
         var _loc3_:String = null;
         var _loc2_:ServiceInfo = null;
         if(typeof param1 == "string")
         {
            _loc2_ = this.serviceIdMap[param1];
         }
         else
         {
            _loc3_ = getQualifiedClassName(param1);
            _loc2_ = this.serviceInterfaceMap[_loc3_];
         }
         return _loc2_;
      }
      
      private function onBuildedService(param1:ServiceInfo) : void
      {
         var _loc3_:Object = null;
         var _loc4_:Function = null;
         var _loc5_:* = undefined;
         var _loc6_:Object = null;
         var _loc7_:Boolean = false;
         var _loc8_:ApplicationDomain = null;
         var _loc2_:Array = this.waitingMap[param1.id];
         if(_loc2_ == null || _loc2_.length == 0)
         {
            return;
         }
         for each(_loc3_ in _loc2_)
         {
            param1 = _loc3_["si"];
            _loc4_ = _loc3_["cb"];
            _loc5_ = _loc3_["to"];
            _loc6_ = _loc3_["ps"];
            _loc7_ = Boolean(_loc3_["ts"]);
            _loc8_ = _loc3_["dm"];
            this._tryGetService(param1,_loc4_,_loc5_,_loc6_,_loc7_,_loc8_);
         }
         this.waitingMap[param1.id] = [];
      }
      
      public function getServices(param1:Class) : Array
      {
         var _loc4_:ServiceInfo = null;
         var _loc5_:IService = null;
         var _loc2_:Array = new Array();
         var _loc3_:String = getQualifiedClassName(param1);
         for each(_loc4_ in _loc2_)
         {
            if(_loc4_.interfaceType == _loc3_)
            {
               _loc5_ = this.getService(_loc4_.id);
               _loc2_.push(_loc5_);
            }
         }
         return _loc2_;
      }
      
      public function tryGetService(param1:*, param2:Function = null, param3:* = null, param4:Object = null, param5:Boolean = false) : *
      {
         var _loc5_:ServiceInfo = this.getServiceInfo(param1);
         if(_loc5_ == null)
         {
            // REVIVAL: the live code standing in for lost 2014 code asks for services of later
            // years; one the rebuilt table lacks is told to the page and left out, not thrown (it
            // would stop a scene from opening).
            Trace.log("no service " + param1 + " in the 2014 table; left out");
            return null;
         }
         var _loc6_:Boolean = param5;
         if(_loc5_.locatorType == "mmo.interfaces.DefaultLocator" && ConfigReader.instance.xmlDocument.domain == "true")
         {
            _loc6_ = true;
         }
         if(this.initingServices.indexOf(_loc5_.id) != -1)
         {
            this.addWaitingService(_loc5_,param2,param3,param4,_loc6_,null);
            return null;
         }
         return this._tryGetService(_loc5_,param2,param3,param4,_loc6_,null);
      }
      
      // REVIVAL: the later names of these, as the later modules call them.
      public function tryGetServiceToDomain(param1:*, param2:ApplicationDomain, param3:Function = null, param4:* = null, param5:Object = null) : *
      {
         return this.tryGetService2D(param1,param2,param3,param4,param5);
      }

      public function getService4BL(param1:*) : *
      {
         return this.getService(param1);
      }

      public function initService(param1:*) : void
      {
         if(param1 != null)
         {
            param1.init();
         }
      }

      public function tryGetService2D(param1:*, param2:ApplicationDomain, param3:Function = null, param4:* = null, param5:Object = null) : *
      {
         var _loc6_:ServiceInfo = this.getServiceInfo(param1);
         if(_loc6_ == null)
         {
            // REVIVAL: the live code standing in for lost 2014 code asks for services of later
            // years; one the rebuilt table lacks is told to the page and left out, not thrown (it
            // would stop a scene from opening).
            Trace.log("no service " + param1 + " in the 2014 table; left out");
            return null;
         }
         if(_loc6_.locatorType != "mmo.interfaces.DefaultLocator")
         {
            param2 = ApplicationDomain.currentDomain;
         }
         if(this.initingServices.indexOf(_loc6_.id) != -1)
         {
            this.addWaitingService(_loc6_,param3,param4,param5,false,param2);
            return null;
         }
         return this._tryGetService(_loc6_,param3,param4,param5,false,param2);
      }
      
      public function getService(param1:*, param2:Object = null) : *
      {
         var serviceBuilder:ServiceBuilder;
         var mycallback:Function;
         var service:IService;
         var context:ServiceBuildContext = null;
         var value:* = param1;
         var params:Object = param2;
         var serviceInfo:ServiceInfo = this.getServiceInfo(value);
         if(serviceInfo == null)
         {
            throw new Error("无法找到Service: " + value + " 的配置信息！");
         }
         if(this.initingServices.indexOf(serviceInfo.id) != -1)
         {
            throw new Error("不能直接获取正在初始化的Service，改用tryGetService！！！");
         }
         context = new ServiceBuildContext(serviceInfo,null,this,params,false,null);
         mycallback = function():*
         {
            if(context.service == null)
            {
               throw new Error("getService:" + value + "失败");
            }
         };
         context.callback = mycallback;
         serviceBuilder = ServiceBuilder.getNormalBuilder();
         service = serviceBuilder.build(context);
         serviceBuilder.dispose();
         return service;
      }
   }
}

