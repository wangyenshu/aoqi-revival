package mmo.interfaces
{
   import flash.utils.getQualifiedClassName;
   import mmo.interfaces.servicebuilder.ServiceInitState;
   
   public class ServiceInfo
   {
      
      public var swf:String;
      
      public var injectObjects:Array = null;
      
      public var refFiles:Array = null;
      
      public var serviceType:String;
      
      public var locatorType:String;
      
      public var state:int;
      
      public var interfaceType:String;
      
      public var id:String;
      
      public var locator:IServiceLocator;
      
      public function ServiceInfo(param1:String, param2:*, param3:String, param4:String, param5:* = null, param6:Array = null, param7:Array = null)
      {
         var _loc9_:String = null;
         this.state = ServiceInitState.none;
         super();
         this.id = param1;
         this.serviceType = param3;
         this.swf = param4;
         this.injectObjects = param7;
         if(this.injectObjects == null)
         {
            this.injectObjects = [];
         }
         this.refFiles = param6;
         if(this.refFiles == null)
         {
            this.refFiles = [];
         }
         var _loc8_:String = typeof param2;
         if(_loc8_ == "string")
         {
            this.interfaceType = String(param2);
         }
         else
         {
            this.interfaceType = getQualifiedClassName(Class(param2));
         }
         if(param5 == null)
         {
            this.locatorType = "mmo.interfaces.DefaultLocator";
         }
         else
         {
            _loc9_ = typeof param5;
            if(_loc9_ == "string")
            {
               this.locatorType = String(param5);
            }
            else
            {
               this.locatorType = getQualifiedClassName(Class(param5));
            }
            this.locatorType = this.locatorType.replace("::",".");
         }
      }
      
      public function clone() : ServiceInfo
      {
         return new ServiceInfo(this.id,this.interfaceType,this.serviceType,this.swf,null,this.refFiles,this.injectObjects);
      }
   }
}

