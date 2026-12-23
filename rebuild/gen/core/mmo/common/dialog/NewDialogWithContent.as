// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog
{
   import mmo.common.AlignType;
   import mmo.common.aoqi.core.AQGPanel;
   
   public class NewDialogWithContent
   {
      
      public function NewDialogWithContent()
      {
         super();
      }
      
      public static function showCommonDialogWithH5(param1:String, param2:String = "") : void
      {
         var _loc3_:AQGPanel = new AQGPanel("common/dialog/dialog.fui","MessageDialogWithTitle");
         _loc3_.setText("txtMessage",param1);
         _loc3_.setText("txtTitle",param2);
         _loc3_.show(AlignType.MIDDLE_CENTER);
      }
      
      public static function showLingChuPeriodBufferChangeDialog() : void
      {
         NewDialogWithContent.showCommonDialogWithH5("灵初时代初期,\n" + "双方使用的神运时代精灵获得额外的属性加成效\n" + "果:双攻提升6万、双防提升8万、生命值与生命值\n" + "上限提升100%","灵初时代属性调整相关");
      }
   }
}

