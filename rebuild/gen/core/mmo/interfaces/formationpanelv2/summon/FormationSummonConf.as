// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formationpanelv2.summon
{
   import flash.geom.Point;
   import mmo.interfaces.formationpanelv2.FormationPanelComponentConf;
   
   public class FormationSummonConf extends FormationPanelComponentConf
   {
      
      public var summonSelectCls:String = "mmo.formationpanelv2.SummonSelect";
      
      public var summonListCls:String = "mmo.formationpanelv2.SummonList";
      
      public var listPoint:Point = new Point(413.95,82);
      
      public var judgeSummonerByPetDic:Boolean = true;
      
      public var cancelSummonInList:Boolean = false;
      
      public function FormationSummonConf()
      {
         super();
      }
   }
}

