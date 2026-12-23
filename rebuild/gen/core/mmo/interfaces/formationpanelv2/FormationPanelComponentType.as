// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formationpanelv2
{
   import mmo.interfaces.formationpanelv2.fightpower.FormationFightPowerConf;
   import mmo.interfaces.formationpanelv2.formationbar.FormationBarConf;
   import mmo.interfaces.formationpanelv2.heroskill.FormationHeroSkillConf;
   import mmo.interfaces.formationpanelv2.icon.FormationIconConf;
   import mmo.interfaces.formationpanelv2.panelbg.FormationPanelBgConf;
   import mmo.interfaces.formationpanelv2.psychics.FormationPsychicsConf;
   import mmo.interfaces.formationpanelv2.ride.FormationRideConf;
   import mmo.interfaces.formationpanelv2.summon.FormationSummonConf;
   import mmo.interfaces.formationpanelv2.transform.FormationTransformConf;
   
   public class FormationPanelComponentType
   {
      
      private static var tmp:int = 1;
      
      private static const LIST:Vector.<FormationPanelComponentType> = new Vector.<FormationPanelComponentType>();
      
      public static const PANEL_BG:FormationPanelComponentType = create(FormationPanelBgConf);
      
      public static const FIGHT_POWER:FormationPanelComponentType = create(FormationFightPowerConf);
      
      public static const FORMATION_BAR:FormationPanelComponentType = create(FormationBarConf);
      
      public static const PSYCHICS:FormationPanelComponentType = create(FormationPsychicsConf);
      
      public static const TRANSFORM:FormationPanelComponentType = create(FormationTransformConf);
      
      public static const ICON:FormationPanelComponentType = create(FormationIconConf);
      
      public static const SUMMON:FormationPanelComponentType = create(FormationSummonConf,[ICON]);
      
      public static const HERO_SKILL:FormationPanelComponentType = create(FormationHeroSkillConf);
      
      public static const RIDE:FormationPanelComponentType = create(FormationRideConf);
      
      public static const END:FormationPanelComponentType = LIST[LIST.length - 1];
      
      private var _tag:int;
      
      private var _preT:Array;
      
      private var _confCls:Class;
      
      public function FormationPanelComponentType()
      {
         super();
      }
      
      private static function create(param1:Class, param2:Array = null) : FormationPanelComponentType
      {
         var _loc3_:FormationPanelComponentType = new FormationPanelComponentType();
         _loc3_._tag = tmp;
         _loc3_._confCls = param1;
         tmp *= 2;
         _loc3_._preT = param2;
         LIST.push(_loc3_);
         return _loc3_;
      }
      
      public static function get list() : Vector.<FormationPanelComponentType>
      {
         return LIST.concat();
      }
      
      public static function get ALL() : FormationPanelComponentType
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         while(_loc2_ < LIST.length)
         {
            _loc1_ |= LIST[_loc2_]._tag;
            _loc2_++;
         }
         var _loc3_:FormationPanelComponentType = new FormationPanelComponentType();
         _loc3_._tag = _loc1_;
         return _loc3_;
      }
      
      public static function withOut(param1:Array) : FormationPanelComponentType
      {
         var _loc3_:int = 0;
         var _loc2_:FormationPanelComponentType = ALL;
         if(param1 != null)
         {
            _loc3_ = 0;
            while(_loc3_ < param1.length)
            {
               _loc2_._tag &= ~param1[_loc3_]._tag;
               _loc3_++;
            }
         }
         return _loc2_;
      }
      
      public static function withSome(param1:Array) : FormationPanelComponentType
      {
         var _loc3_:int = 0;
         var _loc2_:FormationPanelComponentType = new FormationPanelComponentType();
         _loc2_._tag = 0;
         if(param1 != null)
         {
            _loc3_ = 0;
            while(_loc3_ < param1.length)
            {
               _loc2_._tag |= param1[_loc3_]._tag;
               _loc3_++;
            }
         }
         return _loc2_;
      }
      
      public function get tag() : int
      {
         return this._tag;
      }
      
      public function get preT() : Array
      {
         return this._preT == null ? [] : this._preT.concat();
      }
      
      public function get confCls() : Class
      {
         return this._confCls;
      }
   }
}

