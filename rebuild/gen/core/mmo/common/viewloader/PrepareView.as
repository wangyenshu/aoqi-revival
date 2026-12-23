// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.viewloader
{
   public class PrepareView
   {
      
      public var viewContainer:ViewContainer;
      
      public var className:String;
      
      public var fileName:String;
      
      public function PrepareView(param1:ViewContainer, param2:String, param3:String)
      {
         super();
         this.viewContainer = param1;
         this.className = param2;
         this.fileName = param3;
      }
      
      public function dispose() : void
      {
         if(this.viewContainer != null)
         {
            this.viewContainer.dispose();
            this.viewContainer = null;
         }
      }
   }
}

