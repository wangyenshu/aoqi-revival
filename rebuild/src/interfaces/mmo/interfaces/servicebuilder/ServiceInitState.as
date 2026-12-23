package mmo.interfaces.servicebuilder
{
   public class ServiceInitState
   {
      
      public static const none:int = -1;
      
      public static const downloadRefs:int = 1;
      
      public static const download:int = 2;
      
      public static const created:int = 3;
      
      public static const injected:int = 4;
      
      public static const inited:int = 5;
      
      public function ServiceInitState()
      {
         super();
      }
   }
}

