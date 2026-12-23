package mmo.interfaces
{
   import flash.system.ApplicationDomain;
   
   public class SingleLocator extends DefaultLocator
   {
      
      private var service:IService;
      
      public function SingleLocator(param1:ServiceInfo)
      {
         super(param1,ApplicationDomain.currentDomain);
      }
      
      override public function getInstance() : IService
      {
         if(this.service == null)
         {
            this.service = super.getInstance();
         }
         return this.service;
      }
   }
}

