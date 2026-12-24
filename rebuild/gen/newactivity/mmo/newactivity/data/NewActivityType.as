// LATER: decompiled from the live newactivity/newactivityservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.newactivity.data
{
   import com.adobe.utils.StringUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.newactivity.INewActivityService;
   
   public class NewActivityType
   {
      
      public static const Normal_Activity:String = "normal";
      
      public static const Scene_Activity:String = "scene";
      
      public static const World_Activity:String = "world";
      
      public static const CommonEvent:String = "CommonEvent";
      
      public static const TryGetService:String = "GetService";
      
      public static const ChargeActivity:String = "ChargeActivity";
      
      public static const NewActivity:String = "NewActivity";
      
      public static const AddGuideArrow:String = "AddGuideArrow";
      
      public static const LoadScene:String = "LoadScene";
      
      public static const ShowDialog:String = "ShowDialog";
      
      public static const TryAsyncGetServices:String = "AsyncGetServices";
      
      public function NewActivityType()
      {
         super();
      }
      
      public static function initNewAcivity(param1:String, param2:Object = null) : void
      {
         if(StringUtil.isNullOrEmpty(param1))
         {
            return;
         }
         var _loc3_:INewActivityService = ServiceContainer.getService(INewActivityService);
         _loc3_.loadAndInitNormalActivity(param1,param2);
      }
   }
}

