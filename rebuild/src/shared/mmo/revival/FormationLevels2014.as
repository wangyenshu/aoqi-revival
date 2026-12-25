// REVIVAL: the levels of the 2014 formations (阵型: learned at level 1, up to 10 with 阵型升级). The live
// classes keep every formation at level 10; the patched FormationDefine (tools/data/core-patches.json)
// reads the player's level from FormationDefine.playerLevels, which Formation.create fills from the
// server's list. A level-up (PJXExtension 2_2_13) gives the new level only in the formation service's
// event (FormationEvent.LEVEL_UP_FORMATION {id, level}); this keeps it, before the panels redraw on
// the same event. play/BootLoader installs it.
package mmo.revival
{
   import flash.events.Event;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.formation.FormationDefine;
   import mmo.interfaces.formation.FormationEvent;
   import mmo.interfaces.formation.IFormationService;

   public class FormationLevels2014
   {
      private static var installed:Boolean = false;

      public function FormationLevels2014()
      {
         super();
      }

      public static function install() : void
      {
         if(installed)
         {
            return;
         }
         installed = true;
         ServiceContainer.tryGetService(IFormationService, function(svc:IFormationService, p:Object):void
         {
            svc.addEventListener(FormationEvent.LEVEL_UP_FORMATION, function(e:Event):void
            {
               try
               {
                  var params:Object = (e as Object).params;
                  if(params != null && int(params.id) > 0 && int(params.level) > 0)
                  {
                     FormationDefine.playerLevels[int(params.id)] = int(params.level);
                  }
               }
               catch(err:Error)
               {
               }
            }, false, 1000);
         });
      }
   }
}
