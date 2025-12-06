package org.example.rideshare.service;

import org.example.rideshare.dto.CreateRideRequest;
import org.example.rideshare.dto.RideResponse;
import org.example.rideshare.exception.BadRequestException;
import org.example.rideshare.exception.NotFoundException;
import org.example.rideshare.model.Ride;
import org.example.rideshare.model.User;
import org.example.rideshare.repository.RideRepository;
import org.example.rideshare.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;

import java.util.Date;
import java.util.List;
import java.util.stream.Collectors;

@Service
public class RideService {

    @Autowired
    private RideRepository rideRepository;

    @Autowired
    private UserRepository userRepository;

    private String getCurrentUsername() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        return authentication.getName();
    }

    private User getCurrentUser() {
        String username = getCurrentUsername();
        return userRepository.findByUsername(username)
                .orElseThrow(() -> new NotFoundException("User not found"));
    }

    public RideResponse createRide(CreateRideRequest request) {
        User user = getCurrentUser();

        if (!user.getRole().equals("ROLE_USER")) {
            throw new BadRequestException("Only users with ROLE_USER can request rides");
        }

        Ride ride = new Ride();
        ride.setUserId(user.getId());
        ride.setPickupLocation(request.getPickupLocation());
        ride.setDropLocation(request.getDropLocation());
        ride.setStatus("REQUESTED");
        ride.setCreatedAt(new Date());

        ride = rideRepository.save(ride);

        return convertToResponse(ride);
    }

    public List<RideResponse> getPendingRides() {
        User user = getCurrentUser();

        if (!user.getRole().equals("ROLE_DRIVER")) {
            throw new BadRequestException("Only drivers can view pending rides");
        }

        List<Ride> rides = rideRepository.findByStatus("REQUESTED");
        return rides.stream().map(this::convertToResponse).collect(Collectors.toList());
    }

    public RideResponse acceptRide(String rideId) {
        User driver = getCurrentUser();

        if (!driver.getRole().equals("ROLE_DRIVER")) {
            throw new BadRequestException("Only drivers can accept rides");
        }

        Ride ride = rideRepository.findById(rideId)
                .orElseThrow(() -> new NotFoundException("Ride not found"));

        if (!ride.getStatus().equals("REQUESTED")) {
            throw new BadRequestException("Ride is not in REQUESTED status");
        }

        ride.setDriverId(driver.getId());
        ride.setStatus("ACCEPTED");

        ride = rideRepository.save(ride);

        return convertToResponse(ride);
    }

    public RideResponse completeRide(String rideId) {
        User user = getCurrentUser();

        Ride ride = rideRepository.findById(rideId)
                .orElseThrow(() -> new NotFoundException("Ride not found"));

        if (!ride.getStatus().equals("ACCEPTED")) {
            throw new BadRequestException("Ride must be in ACCEPTED status to complete");
        }

        // Verify user is either the passenger or the driver
        if (!ride.getUserId().equals(user.getId()) && !ride.getDriverId().equals(user.getId())) {
            throw new BadRequestException("You are not authorized to complete this ride");
        }

        ride.setStatus("COMPLETED");

        ride = rideRepository.save(ride);

        return convertToResponse(ride);
    }

    public List<RideResponse> getUserRides() {
        User user = getCurrentUser();

        if (!user.getRole().equals("ROLE_USER")) {
            throw new BadRequestException("Only users can view their rides");
        }

        List<Ride> rides = rideRepository.findByUserId(user.getId());
        return rides.stream().map(this::convertToResponse).collect(Collectors.toList());
    }

    private RideResponse convertToResponse(Ride ride) {
        return new RideResponse(
                ride.getId(),
                ride.getUserId(),
                ride.getDriverId(),
                ride.getPickupLocation(),
                ride.getDropLocation(),
                ride.getStatus(),
                ride.getCreatedAt());
    }
}
