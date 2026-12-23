// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.notification
{
   import mmo.common.DisplayUtil;
   import mmo.common.unifiedicon.UnifiedIconLoader;
   
   public class NotifyContentWithIcon extends NotifyContent
   {
      
      private var _materialStr:String;
      
      public function NotifyContentWithIcon(param1:String, param2:String = null, param3:Boolean = true)
      {
         super(param1,param3);
         this._materialStr = param2;
      }
      
      override protected function getCls() : String
      {
         return "NotifyQueueWithIcon";
      }
      
      override protected function update() : void
      {
         super.update();
         DisplayUtil.clearContainer(this._res.getChild("spIcon"));
         UnifiedIconLoader.setIcon(this._res.getChild("spIcon"),this._materialStr,25,true,false);
      }
   }
}

