package com.example.demo.Simulator.Controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.responses.ApiResponses;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import com.example.demo.Simulator.Service.S3UploadService;
import com.example.demo.Simulator.Service.SimulatorService;

@RestController
@RequestMapping("/simulate")
@Tag(name = "Trade Simulator", description = "Endpoints for simulating trade file processing and S3 uploads")
public class SimulatorController {

    private final S3UploadService s3UploadService;
    private final SimulatorService simulatorService;

    public SimulatorController(@Autowired(required = false) S3UploadService s3UploadService,
            SimulatorService simulatorService) {
        this.s3UploadService = s3UploadService;
        this.simulatorService = simulatorService;
    }

    @GetMapping("/run")
    @Operation(
        summary = "Run trade file simulation",
        description = "Processes all files in the ./files directory and uploads them to S3. Each file is uploaded with retry logic (3 attempts). Failed uploads are moved to /failed directory."
    )
    @ApiResponses(value = {
        @ApiResponse(responseCode = "200", description = "Simulation completed successfully"),
        @ApiResponse(responseCode = "500", description = "Error during simulation")
    })
    public String runSimulation() {
        try {
            simulatorService.run();
            return " Simulation complete. Check logs for per-file status.";
        } catch (Exception e) {
            e.printStackTrace();
            return " Error: " + e.getMessage();
        }
    }
}