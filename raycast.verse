#   |-->|-Name--------------------->|-Access--->|-Type/Parameters------------------>|-Parameters/Return------------------------>|-Comments->>
using { /Verse.org }
using { /Verse.org/Native }
using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }
using { /Verse.org/SceneGraph/KeyframedMovement }
using { /Fortnite.com/Devices }
using { /Fortnite.com/Characters }
using { /Verse.org/SpatialMath }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /Verse.org/Colors/NamedColors }

# Class ------------------------------------------------------------------------------------------------------------------------

my_debug_draw                       <public>    := class                            (debug_draw_channel){}

Raycast                             <public>    := class<final_super>               (component)
{

# Constants --------------------------------------------------------------------------------------------------------------------

    DebugDraw                                   : debug_draw = debug_draw           {Channel := my_debug_draw}

# Functions --------------------------------------------------------------------------------------------------------------------

    OnBeginSimulation               <override>()                                    : void =
    {
        (super:)OnBeginSimulation()
        creative_device{}.GetPlayspace().PlayerAddedEvent().Subscribe(SpawnRaycastLoop)
        for(Player : creative_device{}.GetPlayspace().GetPlayers()):
            spawn{RaycastLoop(Player)}
    }

    SpawnRaycastLoop                <public>    (Player : player)                   : void=
    {
        spawn{RaycastLoop(Player)}
    }

    RaycastLoop                     <public>    (Player : player)<suspends>         : void =
    {
        loop
        {
            Sleep(0.1)
            if(PlayerChar                       := Player.GetFortCharacter[],
               PlayerEntity                     := PlayerChar.GetEntity[]
            )
            {
                PlayerLookLocation              := PlayerChar.GetViewLocation()
                PlayerLookRotation              := PlayerChar.GetViewRotation()
                PlayerLookForward               := PlayerLookRotation.GetLocalForward()
                DistanceRange                   := 6000.0
                Displacement                    := PlayerLookForward * DistanceRange
                Collision                       : collision_sphere                  = collision_sphere:
                    Radius                      := 0.5

                DebugDraw.DrawLine(PlayerChar.GetViewLocation(), PlayerLookLocation + Displacement, ?Color := Yellow, ?Duration := 0.5)

                GlobalStart                     := (/Verse.org/SpatialMath:)transform{Translation := PlayerLookLocation.ToLUF(), Rotation := PlayerChar.GetViewRotation().ToLUF()}
                HitsResult                      := PlayerEntity.FindSweepHits(Displacement.ToLUF(), GlobalStart,Collision)

                for(Hit : HitsResult)
                {
                    HitTranslation              := Hit.ContactPosition
                    DebugDraw.DrawSphere(HitTranslation, ?Radius := 20.0, ?Color := Red, ?Duration := 1.0)
                }
            }
        }     
    }
}

  


