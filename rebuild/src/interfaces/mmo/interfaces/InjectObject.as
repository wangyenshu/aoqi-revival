package mmo.interfaces
{
   public class InjectObject
   {
      
      public var serviceNames:Array = [];
      
      public var property:String = "";
      
      public function InjectObject(param1:String, param2:*)
      {
         super();
         this.property = param1;
         if(param2 is String)
         {
            this.serviceNames.push(param2);
         }
         if(param2 is Array)
         {
            this.serviceNames = param2;
         }
      }
   }
}

